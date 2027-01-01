import Foundation

extension Finding {
    private static let longestSlug = 40

    var fixBranchPrefix: String {
        "fix/\(id.lowercased())"
    }

    /// The identifier makes the branch unique, and the title makes it readable on GitHub.
    var fixBranch: String {
        let words = title
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .lowercased()
            .split { !($0.isASCII && ($0.isLetter || $0.isNumber)) }
        var slug = ""
        for word in words where slug.count + word.count < Self.longestSlug {
            slug += "-\(word)"
        }
        return fixBranchPrefix + slug
    }
}
