import SwiftUI

struct HistoryListView: View {
    @EnvironmentObject var historyService: HistoryService

    var body: some View {
        NavigationStack {
            Group {
                if historyService.stories.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(historyService.stories) { story in
                            NavigationLink(destination: HistoryDetailView(story: story)) {
                                StoryRow(story: story)
                            }
                        }
                        .onDelete { offsets in
                            historyService.delete(at: offsets)
                        }
                    }
                }
            }
            .navigationTitle("Storico Storie")
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Text("📚")
                .font(.system(size: 60))
            Text("Nessuna storia ancora")
                .font(.headline)
            Text("Le storie che crei appariranno qui")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

struct StoryRow: View {
    let story: StoryResult

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(story.style.emoji)
                Text(story.title)
                    .font(.headline)
                    .lineLimit(1)
            }
            Text(story.storyText.prefix(80) + "…")
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
            Text(story.createdAt, style: .relative)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}
