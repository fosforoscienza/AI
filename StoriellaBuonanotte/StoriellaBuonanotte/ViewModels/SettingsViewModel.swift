import Foundation

@MainActor
class SettingsViewModel: ObservableObject {
    @Published var apiKeyInput: String = ""
    @Published var isSaved: Bool = false
    @Published var errorMessage: String? = nil
    @Published var hasStoredKey: Bool = false

    init() {
        checkStoredKey()
    }

    func checkStoredKey() {
        hasStoredKey = (try? KeychainService.load()) != nil
    }

    func saveAPIKey() {
        let key = apiKeyInput.trimmingCharacters(in: .whitespaces)
        guard !key.isEmpty else {
            errorMessage = "La API key non può essere vuota."
            return
        }
        guard key.hasPrefix("sk-ant-") else {
            errorMessage = "La API key deve iniziare con 'sk-ant-'."
            return
        }
        do {
            try KeychainService.save(key)
            isSaved = true
            hasStoredKey = true
            apiKeyInput = ""
            errorMessage = nil
        } catch {
            errorMessage = (error as? AppError)?.errorDescription ?? error.localizedDescription
        }
    }

    func deleteAPIKey() {
        do {
            try KeychainService.delete()
            hasStoredKey = false
            isSaved = false
        } catch {
            errorMessage = (error as? AppError)?.errorDescription ?? error.localizedDescription
        }
    }

    var maskedKey: String {
        guard let key = try? KeychainService.load(), key.count > 8 else {
            return "Nessuna API key salvata"
        }
        return "sk-ant-••••••••" + key.suffix(4)
    }
}
