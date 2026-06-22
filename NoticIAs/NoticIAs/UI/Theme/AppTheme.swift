import SwiftUI

enum ThemeMode {
    case normalLight
    case readingMode
    case darkMode
}

struct AppTheme {
    static let shared = AppTheme()
    
    // Configuración actual (podría moverse a un EnvironmentObject para ser dinámica)
    @AppStorage("themeMode") var currentModeRaw: Int = 0
    
    var currentMode: ThemeMode {
        switch currentModeRaw {
        case 0: return .normalLight
        case 1: return .readingMode
        case 2: return .darkMode
        default: return .normalLight
        }
    }
    
    // Colors
    func backgroundColor() -> Color {
        switch currentMode {
        case .normalLight:
            return Color(UIColor.systemBackground) // Blanco/Gris Claro normal
        case .readingMode:
            return Color(red: 0.98, green: 0.95, blue: 0.89) // Sepia / Cálido (papel viejo)
        case .darkMode:
            return Color.black // Negro absoluto
        }
    }
    
    func cardBackgroundColor() -> Color {
        switch currentMode {
        case .normalLight:
            return Color(UIColor.secondarySystemBackground)
        case .readingMode:
            return Color(red: 0.96, green: 0.93, blue: 0.86) // Ligeramente más oscuro que el fondo cálido
        case .darkMode:
            return Color(white: 0.1) // Gris muy oscuro
        }
    }
    
    func textColor() -> Color {
        switch currentMode {
        case .normalLight:
            return Color.primary
        case .readingMode:
            return Color.black // Letra negra estricta para lectura
        case .darkMode:
            return Color.white // Letra blanca
        }
    }
    
    func secondaryTextColor() -> Color {
        switch currentMode {
        case .normalLight:
            return Color.secondary
        case .readingMode:
            return Color(white: 0.2) // Gris oscuro, casi negro
        case .darkMode:
            return Color(white: 0.7) // Gris claro
        }
    }
    
    func accentColor() -> Color {
        switch currentMode {
        case .normalLight:
            return Color.blue
        case .readingMode:
            return Color.black // Sin colores extra en modo lectura
        case .darkMode:
            return Color.purple // Acento morado para el modo noche
        }
    }
    
    // Typography
    func titleFont() -> Font {
        switch currentMode {
        case .normalLight, .darkMode:
            return .system(.title2, design: .default, weight: .bold)
        case .readingMode:
            return .system(.title2, design: .serif, weight: .heavy) // Tirando a negrita
        }
    }
    
    func bodyFont() -> Font {
        switch currentMode {
        case .normalLight, .darkMode:
            return .system(.body, design: .default, weight: .regular)
        case .readingMode:
            return .system(.body, design: .serif, weight: .semibold) // Tirando a negrita
        }
    }
}
