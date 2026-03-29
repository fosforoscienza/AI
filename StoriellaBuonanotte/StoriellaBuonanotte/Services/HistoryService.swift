import Foundation

@MainActor
class HistoryService: ObservableObject {
    @Published var stories: [StoryResult] = []

    private let storageKey = "storiella_history"
    private let maxEntries = 50

    init() {
        load()
    }

    func save(_ story: StoryResult) {
        stories.insert(story, at: 0)
        if stories.count > maxEntries {
            stories = Array(stories.prefix(maxEntries))
        }
        persist()
    }

    func delete(at offsets: IndexSet) {
        stories.remove(atOffsets: offsets)
        persist()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([StoryResult].self, from: data) else { return }
        stories = decoded
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(stories) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}
