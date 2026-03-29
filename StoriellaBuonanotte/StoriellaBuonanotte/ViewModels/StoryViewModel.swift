import Foundation

@MainActor
class StoryViewModel: ObservableObject {
    @Published var storyText: String = ""
    @Published var isGenerating: Bool = false
    @Published var errorMessage: String? = nil
    @Published var isComplete: Bool = false

    private let anthropicService = AnthropicService()
    private var streamTask: Task<Void, Never>?

    func generate(request: StoryRequest, historyService: HistoryService) {
        guard let key = try? KeychainService.load(), !key.isEmpty else {
            errorMessage = AppError.noAPIKey.errorDescription
            return
        }

        streamTask?.cancel()
        storyText = ""
        isGenerating = true
        isComplete = false
        errorMessage = nil

        let systemPrompt = PromptBuilder.systemPrompt
        let userPrompt = PromptBuilder.buildUserPrompt(for: request)
        let savedRequest = request

        streamTask = Task {
            do {
                for try await delta in await anthropicService.streamGeneration(
                    systemPrompt: systemPrompt,
                    userPrompt: userPrompt,
                    apiKey: key
                ) {
                    if Task.isCancelled { break }
                    storyText += delta
                }

                if !Task.isCancelled && !storyText.isEmpty {
                    let result = StoryResult(
                        protagonista: savedRequest.protagonista,
                        antagonista: savedRequest.antagonista,
                        luogo: savedRequest.luogo,
                        style: savedRequest.stile,
                        storyText: storyText
                    )
                    historyService.save(result)
                    isComplete = true
                }
            } catch {
                if !Task.isCancelled {
                    errorMessage = (error as? AppError)?.errorDescription ?? error.localizedDescription
                }
            }
            isGenerating = false
        }
    }

    func stop() {
        streamTask?.cancel()
        isGenerating = false
    }

    func reset() {
        stop()
        storyText = ""
        isComplete = false
        errorMessage = nil
    }
}
