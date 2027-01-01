import OditCore

extension Finding {
    var hasClosedPullRequest: Bool {
        status == .pullRequestCreated && localFix?.pullRequestState == .closed
    }
}
