import Foundation

enum AppError: LocalizedError {
    case noAPIKey
    case networkError(String)
    case apiError(statusCode: Int, message: String)
    case streamParseError(String)
    case keychainError(OSStatus)

    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "API key non configurata. Vai nelle Impostazioni per inserirla."
        case .networkError(let msg):
            return "Errore di rete: \(msg)"
        case .apiError(let code, let msg):
            return "Errore API (\(code)): \(msg)"
        case .streamParseError(let msg):
            return "Errore nel parsing della risposta: \(msg)"
        case .keychainError(let status):
            return "Errore Keychain (codice: \(status))"
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .noAPIKey:
            return "Inserisci una API key Anthropic valida nelle Impostazioni."
        case .apiError(let code, _) where code == 401:
            return "La API key non è valida. Controlla le Impostazioni."
        default:
            return "Riprova tra qualche istante."
        }
    }
}
