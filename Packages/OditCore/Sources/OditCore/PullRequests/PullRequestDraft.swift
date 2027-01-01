import Foundation

/// What the person reads and can change before anything is sent to GitHub.
public struct PullRequestDraft: Equatable, Sendable {
    public var title: String
    public var body: String

    public init(title: String, body: String) {
        self.title = title
        self.body = body
    }

    public init(finding: Finding, fix: LocalFix) {
        self.init(title: fix.title ?? finding.title, body: fix.summary)
    }

    public var isComplete: Bool {
        !commitTitle.isEmpty
    }

    var commitTitle: String {
        title.split(whereSeparator: \.isNewline).joined(separator: " ").trimmingCharacters(in: .whitespaces)
    }
}
