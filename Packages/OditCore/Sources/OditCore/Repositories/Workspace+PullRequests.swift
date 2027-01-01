import Foundation

extension Workspace {
    /// A closed finding is followed too, as long as its fix was not cleaned up after the merge.
    public var findingsWithPullRequest: [Finding] {
        findings.filter { $0.localFix?.pullRequest != nil }
    }

    /// A merge closes the finding at once. The fix keeps its pull request until it is cleaned up, so that an app that
    /// quits in between does it at its next launch.
    public mutating func follow(_ state: PullRequestState, of id: Finding.ID, at date: Date = .now) {
        guard let index = indexOfFindingWithPullRequest(id) else { return }
        findings[index].localFix?.pullRequestState = state
        guard state == .merged else { return }
        findings[index].mergedPullRequest = findings[index].localFix?.pullRequest
        if findings[index].status != .fixed {
            findings[index].status = .fixed
            findings[index].closingDate = date
        }
    }

    /// What is left of a merged fix no longer depends on its pull request: it can be proposed again.
    public mutating func finishCleanUp(of id: Finding.ID, keepsFix: Bool) {
        guard let index = indexOfFindingWithPullRequest(id) else { return }
        findings[index].localFix?.pullRequest = nil
        findings[index].localFix?.pullRequestState = nil
        if !keepsFix {
            findings[index].localFix = nil
        }
    }

    private func indexOfFindingWithPullRequest(_ id: Finding.ID) -> Int? {
        findings.firstIndex { $0.id == id && $0.localFix?.pullRequest != nil }
    }
}
