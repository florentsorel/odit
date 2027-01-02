import Foundation

/// A text that someone else wrote, for an agent. As one JSON value on one line, it cannot end its own item and pass for
/// an instruction.
enum PromptData {
    /// JSON leaves these three as they are, and a model can read them as the start of a new line.
    private static let lineSeparators = ["\u{85}": "\\u0085", "\u{2028}": "\\u2028", "\u{2029}": "\\u2029"]

    static func json(_ value: some Encodable) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        guard let data = try? encoder.encode(value) else { return "null" }
        return lineSeparators.reduce(String(decoding: data, as: UTF8.self)) { text, separator in
            text.replacing(separator.key, with: separator.value)
        }
    }

    static func list(_ values: [some Encodable], indent: String = "") -> String {
        values.map { "\(indent)- \(json($0))" }.joined(separator: "\n")
    }
}
