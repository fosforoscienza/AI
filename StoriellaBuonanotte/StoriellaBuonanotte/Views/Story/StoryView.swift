import SwiftUI

struct StoryView: View {
    @EnvironmentObject var historyService: HistoryService
    @StateObject private var viewModel = StoryViewModel()
    @State private var request = StoryRequest()
    @State private var showOutput = false

    var body: some View {
        NavigationStack {
            if showOutput || viewModel.isGenerating || !viewModel.storyText.isEmpty {
                StoryOutputView(viewModel: viewModel) {
                    viewModel.reset()
                    showOutput = false
                }
            } else {
                StoryFormView(request: $request) {
                    showOutput = true
                    viewModel.generate(request: request, historyService: historyService)
                }
            }
        }
    }
}
