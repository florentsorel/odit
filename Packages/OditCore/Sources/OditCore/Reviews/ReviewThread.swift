import Foundation

/// A remark of a review and its answers. It is about a line of code, or about the whole pull request without a path.
public struct ReviewThread: Identifiable, Equatable, Sendable {
    public struct Comment: Equatable, Sendable {
        public let author: String
        public let isBot: Bool
        public let body: String
        public let page: URL?

        public init(author: String, isBot: Bool, body: String, page: URL?) {
            self.author = author
            self.isBot = isBot
            self.body = body
            self.page = page
        }
    }

    public let id: String
    public let path: String?
    public let lines: ClosedRange<Int>?
    public let isOutdated: Bool
    public let comments: [Comment]
    let diffHunk: String

    public init(
        id: String,
        path: String? = nil,
        lines: ClosedRange<Int>? = nil,
        isOutdated: Bool = false,
        comments: [Comment],
        diffHunk: String = ""
    ) {
        self.id = id
        self.path = path
        self.lines = lines
        self.isOutdated = isOutdated
        self.comments = comments
        self.diffHunk = diffHunk
    }

    public var place: String? {
        guard let path, let lines else { return path }
        return lines.count == 1 ? "\(path):\(lines.lowerBound)" : "\(path):\(lines.lowerBound)-\(lines.upperBound)"
    }

    func isWritten(by login: String?) -> Bool {
        login != nil && comments.first?.author == login
    }

    /// GitHub gives the code from the start of its block to the last line of the remark. The lines of the remark are
    /// all kept, up to a limit.
    public func excerpt(atLeast minimum: Int, atMost maximum: Int) -> FileDiff.Hunk? {
        guard let path, let hunk = FileDiff.read("diff --git a/\(path) b/\(path)\n\(diffHunk)").first?.hunks.first else {
            return nil
        }
        let excerpt = hunk.lines.suffix(min(max(lines?.count ?? 0, minimum), maximum))
        return excerpt.isEmpty ? nil : FileDiff.Hunk(context: hunk.context, lines: Array(excerpt))
    }
}
