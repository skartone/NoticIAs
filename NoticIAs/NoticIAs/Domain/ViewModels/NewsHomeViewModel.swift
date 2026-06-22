import Foundation
import Combine

@MainActor
class NewsHomeViewModel: ObservableObject {
    @Published var articles: [NewsArticle] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var selectedSource: String? = nil // nil significa "Todas"
    
    // Set de URLs leídas
    @Published var readArticlesURLs: Set<String> = []
    
    private let rssService = RSSFeedService()
    
    // Fuentes recomendadas
    let sources = [
        ("Xataka", "https://www.xataka.com/rss2.xml"),
        ("Applesfera", "https://www.applesfera.com/rss2.xml"),
        ("MacRumors", "https://feeds.macrumors.com/MacRumors-All"),
        ("BBC Mundo", "https://feeds.bbci.co.uk/mundo/rss.xml"),
        ("RT", "https://actualidad.rt.com/feeds/all.rss")
    ]
    
    init() {
        loadReadArticles()
    }
    
    var filteredArticles: [NewsArticle] {
        if let source = selectedSource {
            return articles.filter { $0.source == source }
        }
        return articles
    }
    
    func fetchAllNews(force: Bool = false) async {
        if force {
            articles.removeAll()
        }
        
        isLoading = true
        errorMessage = nil
        
        var allArticles: [NewsArticle] = []
        
        await withTaskGroup(of: [NewsArticle]?.self) { group in
            for source in sources {
                group.addTask {
                    do {
                        return try await self.rssService.fetchNews(from: source.1, sourceName: source.0)
                    } catch {
                        print("Error fetching from \(source.0): \(error)")
                        return nil
                    }
                }
            }
            
            for await result in group {
                if let newArticles = result {
                    allArticles.append(contentsOf: newArticles)
                }
            }
        }
        
        // Ordenar por fecha más reciente
        self.articles = allArticles.sorted { $0.date > $1.date }
        self.isLoading = false
        
        // Limpiar caché viejo
        cleanOldCache()
    }
    
    // MARK: - Estado de Lectura
    
    func markAsRead(article: NewsArticle) {
        let urlString = article.url.absoluteString
        if !readArticlesURLs.contains(urlString) {
            readArticlesURLs.insert(urlString)
            saveReadArticles()
        }
    }
    
    func isRead(article: NewsArticle) -> Bool {
        return readArticlesURLs.contains(article.url.absoluteString)
    }
    
    private func saveReadArticles() {
        let array = Array(readArticlesURLs)
        UserDefaults.standard.set(array, forKey: "readArticlesURLs")
    }
    
    private func loadReadArticles() {
        if let array = UserDefaults.standard.array(forKey: "readArticlesURLs") as? [String] {
            readArticlesURLs = Set(array)
        }
    }
    
    // MARK: - Mantenimiento de Caché
    
    private func cleanOldCache() {
        let currentCacheKeys = Set(articles.map { "gemmaCache_\($0.url.absoluteString)" })
        let allDefaults = UserDefaults.standard.dictionaryRepresentation()
        
        for key in allDefaults.keys where key.hasPrefix("gemmaCache_") {
            if !currentCacheKeys.contains(key) {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
    }
}
