import Foundation

extension Fixer {
    /// Can be called again after a failure: what was already committed or pushed is kept.
    public func createPullRequest(
        _ draft: PullRequestDraft,
        for finding: Finding,
        coAuthor: CoAuthor? = nil
    ) async throws -> URL {
        guard let fix = finding.localFix else { throw AuditError.unexpected }
        let token = try await pullRequests.token()
        let author = try await pullRequests.author(in: finding.repositoryID)
        do {
            try await workshop.commit(finding, title: draft.commitTitle, author: author, coAuthor: coAuthor)
            try await workshop.push(finding, to: fix.branch, token: token)
        } catch AuditError.gitFailed(let details) {
            throw AuditError.pullRequestFailed(details: details)
        }
        return try await pullRequests.create(draft, from: fix.branch, in: finding.repositoryID)
    }

    /// Returns whether the fix was kept, because it holds work that the pull request does not have.
    public func cleanUp(_ finding: Finding, mergedIn pullRequest: PullRequest, token: String) async -> Bool {
        let keepsFix = await workshop.holdsUnsentWork(finding, missingFrom: pullRequest, token: token)
        if !keepsFix {
            await discard(finding)
        }
        return keepsFix
    }
}
