import AppKit
import OditCore
import os

extension AppModel {
    private static let pullRequestCheckInterval = Duration.seconds(300)
    private static let pullRequestCheckTolerance = Duration.seconds(30)

    /// A pull request is often merged in the browser: coming back to the app is when the person expects to see it.
    func followPullRequests() {
        Task {
            let returns = NotificationCenter.default.notifications(named: NSApplication.didBecomeActiveNotification)
            for await _ in returns.map({ _ in }) {
                await checkPullRequests()
            }
        }
        Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: Self.pullRequestCheckInterval, tolerance: Self.pullRequestCheckTolerance)
                await checkPullRequests()
            }
        }
    }

    func checkPullRequests() async {
        guard gitHubSignIn.isSignedIn, !isCheckingPullRequests else { return }
        isCheckingPullRequests = true
        defer { isCheckingPullRequests = false }
        for finding in workspace.findingsWithPullRequest {
            await checkPullRequest(of: finding.id)
        }
    }

    private func checkPullRequest(of id: Finding.ID) async {
        guard let page = workspace.finding(id: id)?.localFix?.pullRequest else { return }
        do {
            let pullRequest = try await gitHub.pullRequest(at: page)
            let token = try await gitHub.accessToken()
            await follow(pullRequest, at: page, of: id, token: token)
            if pullRequest.state == .open {
                await loadReviews(of: id)
            }
        } catch {
            Logger(subsystem: "local.odit.Odit", category: "pull requests")
                .error("The pull request of \(id) was not checked: \(String(describing: error))")
        }
    }

    /// The person can act on the finding while GitHub answers, so it is read again.
    private func follow(_ pullRequest: PullRequest, at page: URL, of id: Finding.ID, token: String) async {
        guard let finding = workspace.finding(id: id), let fix = finding.localFix, fix.pullRequest == page,
              fix.pullRequestState != pullRequest.state, busyFindingIDs.insert(id).inserted
        else { return }
        defer { busyFindingIDs.remove(id) }
        let isMerged = pullRequest.state == .merged
        let keepsFix = isMerged ? await fixer.cleanUp(finding, mergedIn: pullRequest, token: token) : true
        workspace.follow(pullRequest.state, of: id, keepsFix: keepsFix, at: pullRequest.mergeDate ?? .now)
    }
}
