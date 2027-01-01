/// Git puts a path between quotes when it has a quote, a backslash or a control character, and escapes them like in C.
enum GitPath {
    private static let escapes: [Character: UInt8] = [
        "a": 7, "b": 8, "t": 9, "n": 10, "v": 11, "f": 12, "r": 13, "\"": 34, "\\": 92,
    ]

    static func read(_ text: Substring) -> String {
        guard text.count >= 2, text.hasPrefix("\""), text.hasSuffix("\"") else { return String(text) }
        var rest = text.dropFirst().dropLast()
        var bytes: [UInt8] = []
        while let character = rest.popFirst() {
            if character == "\\" {
                bytes.append(contentsOf: takeEscape(from: &rest))
            } else {
                bytes.append(contentsOf: String(character).utf8)
            }
        }
        return String(decoding: bytes, as: UTF8.self)
    }

    private static func takeEscape(from rest: inout Substring) -> [UInt8] {
        if let byte = UInt8(rest.prefix(3), radix: 8), rest.count >= 3 {
            rest = rest.dropFirst(3)
            return [byte]
        }
        return rest.popFirst().flatMap { escapes[$0] }.map { [$0] } ?? []
    }
}
