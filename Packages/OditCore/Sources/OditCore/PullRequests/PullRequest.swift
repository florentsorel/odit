import Foundation

/// What GitHub says about a pull request.
public struct PullRequest: Equatable, Sendable {
    public let number: Int
    public let state: PullRequestState
    public let headCommit: String
    public let mergeDate: Date?
}
