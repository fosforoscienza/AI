import Foundation

final class SSEParser {
    func parseDelta(_ line: String) -> String? {
        guard line.hasPrefix("data: "), !line.contains("[DONE]") else { return nil }
        let jsonString = String(line.dropFirst(6))
        guard let data = jsonString.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let delta = json["delta"] as? [String: Any],
              delta["type"] as? String == "text_delta",
              let text = delta["text"] as? String else { return nil }
        return text
    }
}
