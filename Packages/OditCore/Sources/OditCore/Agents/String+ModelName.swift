extension String {
    private static let acronyms: Set<String> = ["gpt", "oss"]
    private static let shortestDate = 6

    /// `Claude Opus 5.6` for `claude-opus-5-6`. Only letters, digits and dots are kept: the name ends up in a commit.
    var readableModelName: String {
        let parts: [String] = prefix { $0 != "[" }
            .split { !($0.isASCII && ($0.isLetter || $0.isNumber || $0 == ".")) }
            .map { String($0) }
            .filter { !($0.count >= Self.shortestDate && $0.allSatisfy(\.isNumber)) }
        var words: [String] = []
        for part in parts {
            if let last = words.last, last.isVersion, part.isVersion {
                words[words.count - 1] = "\(last).\(part)"
            } else {
                words.append(Self.acronyms.contains(part.lowercased()) ? part.uppercased() : part.capitalizedFirst)
            }
        }
        return words.joined(separator: " ")
    }

    private var capitalizedFirst: String {
        prefix(1).uppercased() + dropFirst()
    }

    private var isVersion: Bool {
        allSatisfy { $0.isNumber || $0 == "." }
    }
}
