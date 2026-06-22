import Foundation

struct NewsArticle: Identifiable, Equatable {
    let id: String
    let title: String
    let source: String
    let date: Date
    let excerpt: String
    let url: URL
    let imageUrl: URL?
    
    // Almacena el resumen generado por Gemma si existe
    var gemmaSummary: String?
    var gemmaTags: [String]?
    
    // Flag para saber si el LLM está procesando
    var isAnalyzing: Bool = false
    
    init(id: String = UUID().uuidString, title: String, source: String, date: Date, excerpt: String, url: URL, imageUrl: URL? = nil) {
        self.id = id
        self.title = title
        self.source = source
        self.date = date
        self.excerpt = excerpt
        self.url = url
        self.imageUrl = imageUrl
    }
    
    static func == (lhs: NewsArticle, rhs: NewsArticle) -> Bool {
        lhs.id == rhs.id
    }
}
