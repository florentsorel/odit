import Foundation

extension Workspace {
    /// A finding the person already marked as fixed is followed too, to delete its fix once it is merged.
    public var findingsWithPullRequest: [Finding] {
        findings.filter { $0.localFix?.pullRequest != nil }
    }

    /// Once its pull request is merged, what is left of a fix no longer depends on it: it can be proposed again.
    public mutating func follow(_ state: PullRequestState, of id: Finding.ID, keepsFix: Bool, at date: Date = .now) {
        guard let index = findings.firstIndex(where: { $0.id == id && $0.localFix?.pullRequest != nil }) else { return }
        guard state == .merged else {
            findings[index].localFix?.pullRequestState = state
            return
        }
        if findings[index].status != .fixed {
            findings[index].status = .fixed
            findings[index].closingDate = date
        }
        findings[index].mergedPullRequest = findings[index].localFix?.pullRequest
        findings[index].localFix?.pullRequest = nil
        findings[index].localFix?.pullRequestState = nil
        if !keepsFix {
            findings[index].localFix = nil
        }
    }
}
