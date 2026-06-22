import Foundation

class RSSFeedService: NSObject, XMLParserDelegate {
    
    private var articles: [NewsArticle] = []
    
    private var currentElement: String = ""
    private var currentTitle: String = ""
    private var currentDescription: String = ""
    private var currentLink: String = ""
    private var currentPubDate: String = ""
    private var currentImageUrl: String? = nil
    
    private var currentSource: String = ""
    
    func fetchNews(from urlString: String, sourceName: String) async throws -> [NewsArticle] {
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        self.articles = []
        self.currentSource = sourceName
        
        let parser = XMLParser(data: data)
        parser.delegate = self
        
        if parser.parse() {
            return articles
        } else {
            throw URLError(.cannotParseResponse)
        }
    }
    
    // MARK: - XMLParserDelegate
    
    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
        currentElement = elementName
        if currentElement == "item" {
            currentTitle = ""
            currentDescription = ""
            currentLink = ""
            currentPubDate = ""
            currentImageUrl = nil
        }
        
        // Atrapar imagen en <enclosure> o <media:content>
        if currentElement == "enclosure" || currentElement == "media:content" {
            if let urlString = attributeDict["url"], currentImageUrl == nil {
                // Verificar si es imagen (a veces son audios/videos)
                if let type = attributeDict["type"], type.starts(with: "image") {
                    currentImageUrl = urlString
                } else if urlString.lowercased().hasSuffix(".jpg") || urlString.lowercased().hasSuffix(".png") || urlString.lowercased().hasSuffix(".jpeg") {
                    currentImageUrl = urlString
                }
            }
        }
    }
    
    func parser(_ parser: XMLParser, foundCharacters string: String) {
        let trimmedString = string.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedString.isEmpty { return }
        
        switch currentElement {
        case "title":
            currentTitle += string
        case "description":
            currentDescription += string
        case "link":
            currentLink += string
        case "pubDate":
            currentPubDate += string
        default:
            break
        }
    }
    
    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        if elementName == "item" {
            
            // Extract image from description if we don't have one yet
            if currentImageUrl == nil {
                if let range = currentDescription.range(of: "(?i)<img[^>]+src=[\"']([^\"']+)[\"']", options: .regularExpression) {
                    let imgTag = String(currentDescription[range])
                    if let srcRange = imgTag.range(of: "src=[\"']([^\"']+)[\"']", options: .regularExpression) {
                        let srcAttr = String(imgTag[srcRange])
                        let urlOnly = srcAttr.replacingOccurrences(of: "src=", with: "").replacingOccurrences(of: "\"", with: "").replacingOccurrences(of: "'", with: "")
                        currentImageUrl = urlOnly
                    }
                }
            }
            
            // Clean up description HTML and weird JS artifacts
            var cleanExcerpt = currentDescription
            // Quitar todo lo que está entre <script> y </script>
            cleanExcerpt = cleanExcerpt.replacingOccurrences(of: "<script[^>]*>[\\s\\S]*?<\\/script>", with: "", options: .regularExpression, range: nil)
            // Quitar estilos
            cleanExcerpt = cleanExcerpt.replacingOccurrences(of: "<style[^>]*>[\\s\\S]*?<\\/style>", with: "", options: .regularExpression, range: nil)
            // Quitar tags HTML generales
            cleanExcerpt = cleanExcerpt.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression, range: nil)
            // Limpiar &nbsp; y otros caracteres
            cleanExcerpt = cleanExcerpt.replacingOccurrences(of: "&nbsp;", with: " ")
            cleanExcerpt = cleanExcerpt.replacingOccurrences(of: "&quot;", with: "\"")
            cleanExcerpt = cleanExcerpt.replacingOccurrences(of: "&amp;", with: "&")
            cleanExcerpt = cleanExcerpt.replacingOccurrences(of: "&#8220;", with: "\"")
            cleanExcerpt = cleanExcerpt.replacingOccurrences(of: "&#8221;", with: "\"")
            cleanExcerpt = cleanExcerpt.replacingOccurrences(of: "&#8217;", with: "'")
            cleanExcerpt = cleanExcerpt.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Si el extracto queda con basura de JS (como window._JS_MODULES), truncarlo rudimentariamente
            if let jsIndex = cleanExcerpt.range(of: "(function() {")?.lowerBound {
                cleanExcerpt = String(cleanExcerpt[..<jsIndex]).trimmingCharacters(in: .whitespacesAndNewlines)
            }
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "E, d MMM yyyy HH:mm:ss Z"
            let date = dateFormatter.date(from: currentPubDate.trimmingCharacters(in: .whitespacesAndNewlines)) ?? Date()
            
            if let linkUrl = URL(string: currentLink.trimmingCharacters(in: .whitespacesAndNewlines)) {
                let imgUrl = currentImageUrl != nil ? URL(string: currentImageUrl!) : nil
                
                let article = NewsArticle(
                    title: currentTitle.trimmingCharacters(in: .whitespacesAndNewlines),
                    source: currentSource,
                    date: date,
                    excerpt: cleanExcerpt,
                    url: linkUrl,
                    imageUrl: imgUrl
                )
                articles.append(article)
            }
        }
    }
}
