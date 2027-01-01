import OditCore

extension Finding {
    var hasClosedPullRequest: Bool {
        status == .pullRequestCreated && localFix?.pullRequestState == .closed
    }

    /// Until the fix is cleaned up, nobody knows whether it holds more than what was merged.
    var hasWorkLeftAfterMerge: Bool {
        mergedPullRequest != nil && localFix != nil && localFix?.pullRequest == nil
    }
}
