import SwiftUI

struct StoryOutputView: View {
    @ObservedObject var viewModel: StoryViewModel
    let onNewStory: () -> Void

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if viewModel.isGenerating && viewModel.storyText.isEmpty {
                        generatingPlaceholder
                    } else {
                        storyText
                    }

                    if let error = viewModel.errorMessage {
                        errorView(message: error)
                    }

                    actionButtons
                }
                .padding()
                .id("content")
            }
            .onChange(of: viewModel.storyText) { _ in
                withAnimation {
                    proxy.scrollTo("content", anchor: .bottom)
                }
            }
        }
        .navigationTitle("La tua storia 🌙")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Nuova storia") { onNewStory() }
                    .disabled(viewModel.isGenerating)
            }
            if !viewModel.storyText.isEmpty {
                ToolbarItem(placement: .navigationBarTrailing) {
                    ShareLink(item: viewModel.storyText) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
        }
    }

    private var generatingPlaceholder: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Sto scrivendo la tua storia…")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }

    private var storyText: some View {
        Text(viewModel.storyText + (viewModel.isGenerating ? "▋" : ""))
            .font(.body)
            .lineSpacing(8)
            .textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func errorView(message: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)
            Text(message)
                .font(.subheadline)
        }
        .foregroundColor(.orange)
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(10)
    }

    private var actionButtons: some View {
        Group {
            if viewModel.isGenerating {
                Button(action: viewModel.stop) {
                    HStack {
                        Image(systemName: "stop.fill")
                        Text("Ferma")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red.opacity(0.15))
                    .foregroundColor(.red)
                    .cornerRadius(12)
                }
            } else if viewModel.isComplete {
                Button(action: onNewStory) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Nuova storia")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.indigo)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
            }
        }
        .padding(.top, 8)
    }
}
