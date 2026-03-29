import SwiftUI

struct HistoryDetailView: View {
    let story: StoryResult

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 12) {
                    Text(story.style.emoji)
                        .font(.largeTitle)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(story.title)
                            .font(.title2.bold())
                        Text(story.createdAt, style: .date)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Divider()

                Text(story.storyText)
                    .font(.body)
                    .lineSpacing(8)
                    .textSelection(.enabled)
            }
            .padding()
        }
        .navigationTitle("Storia")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                ShareLink(item: story.storyText) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
    }
}
