import Foundation

enum StoryStyle: String, CaseIterable, Identifiable, Codable {
    case avventura
    case amore
    case sfida
    case comico
    case mistero

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .avventura: return "Avventura"
        case .amore:     return "Amore"
        case .sfida:     return "Sfida"
        case .comico:    return "Comico"
        case .mistero:   return "Mistero"
        }
    }

    var emoji: String {
        switch self {
        case .avventura: return "⚔️"
        case .amore:     return "❤️"
        case .sfida:     return "🏆"
        case .comico:    return "😄"
        case .mistero:   return "🔮"
        }
    }

    var systemSymbol: String {
        switch self {
        case .avventura: return "map.fill"
        case .amore:     return "heart.fill"
        case .sfida:     return "trophy.fill"
        case .comico:    return "face.smiling.fill"
        case .mistero:   return "sparkles"
        }
    }
}
