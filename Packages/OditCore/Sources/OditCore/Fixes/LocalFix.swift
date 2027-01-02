import Foundation

/// A fix that an agent wrote on this Mac and that nobody has reviewed yet.
public struct LocalFix: Codable, Equatable, Sendable {
    public let branch: String
    public let baseCommit: String
    /// Missing from the fixes that were written before pull requests existed.
    public let title: String?
    public let summary: String
    public let agentID: Agent.ID
    public let model: String?
    public let date: Date
    public internal(set) var pullRequest: URL?
    public internal(set) var pullRequestState: PullRequestState?
    public internal(set) var reviewFix: ReviewFix?
    var answeredThreadIDs: Set<ReviewThread.ID>?
    /// Missing from the pull requests of the versions that did not tell about new comments.
    var knownThreadIDs: Set<ReviewThread.ID>?
    var isAnswerUnfinished: Bool?

    /// An agent started to answer a review and was interrupted by the end of the app.
    public var hasUnfinishedAnswer: Bool {
        isAnswerUnfinished ?? false
    }

    public init(
        branch: String,
        baseCommit: String,
        title: String? = nil,
        summary: String,
        agentID: Agent.ID,
        model: String?,
        date: Date
    ) {
        self.branch = branch
        self.baseCommit = baseCommit
        self.title = title
        self.summary = summary
        self.agentID = agentID
        self.model = model
        self.date = date
    }
}
