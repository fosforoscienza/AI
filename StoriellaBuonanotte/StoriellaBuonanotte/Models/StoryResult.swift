import Foundation

struct StoryResult: Codable, Identifiable {
    let id: UUID
    let title: String
    let storyText: String
    let style: StoryStyle
    let protagonista: String
    let createdAt: Date

    init(protagonista: String, antagonista: String, luogo: String, style: StoryStyle, storyText: String) {
        self.id = UUID()
        self.title = "\(protagonista) e \(antagonista)"
        self.storyText = storyText
        self.style = style
        self.protagonista = protagonista
        self.createdAt = Date()
    }
}
