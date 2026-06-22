import Foundation

class ContextManager {
    static let shared = ContextManager()
    
    private init() {}
    
    func preparePrompt(for article: NewsArticle) -> String {
        // Truncar el extracto para no desbordar el contexto de Gemma 2B
        let safeExcerpt = article.excerpt.truncated(to: 1500)
        
        return """
        <start_of_turn>user
        Lee la siguiente noticia y explícamela como si fueras mi mejor amigo rolo (de Bogotá, Colombia).
        Usa expresiones típicas rolas (como 'parce', 'pille', 'bacano', 'paila', 'fresco', etc.) pero mantén la explicación clara, directa y con un toque cómico.
        Dime de qué trata el chisme, qué es lo importante y por qué debería importarme. Y al final ponme unas 3 etiquetas separadas por comas.
        
        Título: \(article.title)
        Noticia: \(safeExcerpt)
        <end_of_turn>
        <start_of_turn>model
        """
    }
}
