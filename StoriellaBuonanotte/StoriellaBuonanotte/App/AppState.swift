import Foundation

@MainActor
class AppState: ObservableObject {
    let historyService = HistoryService()
}
