import SwiftUI

@main
struct StoriellaBuonanotteApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(appState)
                .environmentObject(appState.historyService)
        }
    }
}
