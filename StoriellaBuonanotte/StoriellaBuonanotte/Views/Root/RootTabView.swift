import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            StoryView()
                .tabItem {
                    Label("Crea", systemImage: "wand.and.stars")
                }

            HistoryListView()
                .tabItem {
                    Label("Storico", systemImage: "clock.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Impostazioni", systemImage: "gear")
                }
        }
    }
}
