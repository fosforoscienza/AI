import Foundation

actor AnthropicService {
    private let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!
    private let model = "claude-sonnet-4-5"
    private let apiVersion = "2023-06-01"

    func streamGeneration(
        systemPrompt: String,
        userPrompt: String,
        apiKey: String
    ) -> AsyncThrowingStream<String, Error> {
        AsyncThrowingStream { continuation in
            Task {
                do {
                    let request = try self.buildRequest(
                        systemPrompt: systemPrompt,
                        userPrompt: userPrompt,
                        apiKey: apiKey
                    )
                    let (bytes, response) = try await URLSession.shared.bytes(for: request)

                    guard let http = response as? HTTPURLResponse else {
                        continuation.finish(throwing: AppError.networkError("Risposta non valida"))
                        return
                    }

                    if http.statusCode != 200 {
                        var body = ""
                        for try await line in bytes.lines { body += line }
                        continuation.finish(throwing: AppError.apiError(
                            statusCode: http.statusCode,
                            message: Self.extractErrorMessage(from: body)
                        ))
                        return
                    }

                    let parser = SSEParser()
                    for try await line in bytes.lines {
                        if let delta = parser.parseDelta(line) {
                            continuation.yield(delta)
                        }
                    }
                    continuation.finish()
                } catch let error as AppError {
                    continuation.finish(throwing: error)
                } catch {
                    continuation.finish(throwing: AppError.networkError(error.localizedDescription))
                }
            }
        }
    }

    private func buildRequest(systemPrompt: String, userPrompt: String, apiKey: String) throws -> URLRequest {
        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.setValue(apiKey,           forHTTPHeaderField: "x-api-key")
        req.setValue(apiVersion,       forHTTPHeaderField: "anthropic-version")
        req.setValue("application/json", forHTTPHeaderField: "content-type")

        let body: [String: Any] = [
            "model":      model,
            "max_tokens": 1024,
            "stream":     true,
            "system":     systemPrompt,
            "messages":   [["role": "user", "content": userPrompt]]
        ]
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        return req
    }

    private static func extractErrorMessage(from body: String) -> String {
        guard let data = body.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let error = json["error"] as? [String: Any],
              let message = error["message"] as? String else {
            return body.isEmpty ? "Errore sconosciuto" : body
        }
        return message
    }
}
