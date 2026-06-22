import Foundation
import Combine

@MainActor
class NewsDetailViewModel: ObservableObject {
    @Published var article: NewsArticle
    @Published var summaryStream: String = ""
    @Published var tags: [String] = []
    @Published var isAnalyzing: Bool = false
    @Published var error: String?
    
    init(article: NewsArticle) {
        self.article = article
    }
    
    func analyzeWithGemma() {
        guard !isAnalyzing else { return }
        
        let cacheKey = "gemmaCache_\(article.url.absoluteString)"
        
        // Verificar si ya tenemos el resumen cacheado para ahorrar batería!
        if let cachedSummary = UserDefaults.standard.string(forKey: cacheKey) {
            self.parseFinalSummary(cachedSummary)
            return
        }
        
        isAnalyzing = true
        summaryStream = ""
        error = nil
        
        Task {
            do {
                let finalSummary = try await GemmaService.shared.summarize(article: article) { partialStream in
                    // Esta closure se llama en MainActor gracias al DispatchQueue.main.async en GemmaService
                    self.summaryStream = partialStream
                }
                
                // Guardar resultado completo en caché para futuras aperturas
                UserDefaults.standard.set(finalSummary, forKey: cacheKey)
                
                // Parsear ETIQUETAS: de finalSummary
                self.parseFinalSummary(finalSummary)
                self.isAnalyzing = false
                
            } catch {
                self.error = "Error al analizar la noticia: \(error.localizedDescription)"
                self.isAnalyzing = false
            }
        }
    }
    
    private func parseFinalSummary(_ text: String) {
        let lines = text.components(separatedBy: .newlines)
        if let tagLineIndex = lines.firstIndex(where: { $0.uppercased().contains("ETIQUETAS:") }) {
            let tagLine = lines[tagLineIndex]
            let rawTags = tagLine.replacingOccurrences(of: "ETIQUETAS:", with: "", options: .caseInsensitive)
            self.tags = rawTags.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            
            // Eliminar la línea de etiquetas del resumen
            var summaryLines = lines
            summaryLines.remove(at: tagLineIndex)
            self.summaryStream = summaryLines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            self.summaryStream = text.trimmingCharacters(in: .whitespacesAndNewlines)
        }
    }
}
