import Foundation
import LiteRTLM

class GemmaService {
    static let shared = GemmaService()
    
    private var engine: Engine?
    private var initTask: Task<Void, Error>?
    
    private init() {
        initTask = Task {
            try await setupModel()
        }
    }
    
    private func setupModel() async throws {
        // Buscar el modelo gemma4e4b.litertlm en el bundle
        guard let modelPath = Bundle.main.path(forResource: "gemma4e4b", ofType: "litertlm") else {
            print("❌ Gemma Model not found in bundle.")
            throw NSError(domain: "GemmaService", code: 404, userInfo: [NSLocalizedDescriptionKey: "Model file not found"])
        }
        
        do {
            let engineConfig = try EngineConfig(
                modelPath: modelPath, 
                backend: .gpu,
                cacheDir: NSTemporaryDirectory()
            )
            let newEngine = Engine(engineConfig: engineConfig)
            try await newEngine.initialize()
            self.engine = newEngine
            print("✅ Gemma Model loaded successfully via LiteRTLM on GPU.")
        } catch {
            print("❌ Failed to initialize Gemma Engine: \(error)")
            throw error
        }
    }
    
    /// Genera un resumen y etiquetas para la noticia
    func summarize(article: NewsArticle, onUpdate: @escaping (String) -> Void) async throws -> String {
        // Si el motor aún no está listo, esperamos a que la tarea de inicialización termine
        if engine == nil {
            _ = try await initTask?.value
        }
        
        guard let engine = engine else {
            throw NSError(domain: "GemmaService", code: 1, userInfo: [NSLocalizedDescriptionKey: "Model not initialized yet"])
        }
        
        let prompt = ContextManager.shared.preparePrompt(for: article)
        
        // REGLA ESTRICTA: Crear una nueva conversación por cada análisis 
        // para no acumular contexto de noticias anteriores.
        let conversation = try await engine.createConversation()
        let message = Message(prompt)
        
        var finalResponse = ""
        
        let stream = try conversation.sendMessageStream(message)
        for try await chunk in stream {
            finalResponse += chunk.toString
            let currentText = finalResponse
            await MainActor.run {
                onUpdate(currentText)
            }
        }
        
        return finalResponse
    }
}
