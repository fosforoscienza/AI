import Foundation

struct StoryRequest {
    var protagonista: String = ""
    var antagonista: String = ""
    var luogo: String = ""
    var oggettoMagico: String = ""
    var stile: StoryStyle = .avventura

    var isValid: Bool {
        !protagonista.trimmingCharacters(in: .whitespaces).isEmpty &&
        !antagonista.trimmingCharacters(in: .whitespaces).isEmpty &&
        !luogo.trimmingCharacters(in: .whitespaces).isEmpty &&
        !oggettoMagico.trimmingCharacters(in: .whitespaces).isEmpty
    }
}
