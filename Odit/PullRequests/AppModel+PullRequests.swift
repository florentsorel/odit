import AppKit
import OditCore
import os

extension AppModel {
    /// A pull request is often merged in the browser: coming back to the app is when the person expects to see it.
    func followPullRequests() {
        onEach(NSApplication.didBecomeActiveNotification) { $0.checkPullRequestsNow() }
        onEach(NSWindow.didChangeOcclusionStateNotification) { $0.updateWindowVisibility() }
    }

    func openPullRequest(at page: URL) {
        NSWorkspace.shared.open(page)
        pullRequestPace.open(page, at: .now)
        planPullRequestCheck()
    }

    func checkPullRequestsNow() {
        pullRequestPace.checkNow()
        reviewPace.readNow()
        planPullRequestCheck()
    }

    /// The end of a check plans the next one.
    func planPullRequestCheck() {
        guard !isCheckingPullRequests else { return }
        pullRequestTask?.cancel()
        guard let delay = pullRequestPace.delay(for: workspace.findingsWithPullRequest, at: .now) else { return }
        pullRequestTask = Task {
            try? await Task.sleep(for: .seconds(delay), tolerance: .seconds(delay / 10))
            guard !Task.isCancelled, gitHubSignIn.isSignedIn else { return }
            await checkDuePullRequests()
            planPullRequestCheck()
        }
    }

    private func onEach(_ name: Notification.Name, _ action: @escaping (AppModel) -> Void) {
        Task {
            for await _ in NotificationCenter.default.notifications(named: name).map({ _ in }) {
                action(self)
            }
        }
    }

    /// The item of the menu bar has windows too, and they show no finding. They have no title bar.
    private func updateWindowVisibility() {
        pullRequestPace.isWindowVisible = NSApp.windows.contains {
            $0.styleMask.contains(.titled) && $0.occlusionState.contains(.visible)
        }
        planPullRequestCheck()
    }

    private func checkDuePullRequests() async {
        isCheckingPullRequests = true
        defer { isCheckingPullRequests = false }
        let pages = pullRequestPace.duePages(of: workspace.findingsWithPullRequest, at: .now)
        pullRequestPace.start(pages, at: .now)
        for (page, answer) in await answers(at: pages) {
            switch answer {
            case .success(let pullRequest): follow(pullRequest, at: page)
            case .failure(let error): handleFailure(error, at: page)
            }
        }
    }

    private func answers(at pages: Set<URL>) async -> [URL: Result<PullRequest, GitHubError>] {
        do {
            return try await gitHub.pullRequests(at: pages)
        } catch {
            return Dictionary(uniqueKeysWithValues: pages.map { ($0, .failure(GitHubError(error))) })
        }
    }

    private func handleFailure(_ error: GitHubError, at page: URL) {
        pullRequestPace.fail(page, with: error, at: .now)
        Logger(subsystem: "local.odit.Odit", category: "pull requests")
            .error("A pull request was not checked: \(String(describing: error))")
    }

    /// The person can act on the finding while GitHub answers, so it is read again.
    private func follow(_ pullRequest: PullRequest, at page: URL) {
        for finding in workspace.findingsWithPullRequest
        where finding.localFix?.pullRequest == page && !busyFindingIDs.contains(finding.id) {
            let isMerged = pullRequest.state == .merged
            if isMerged || finding.localFix?.pullRequestState != pullRequest.state {
                workspace.follow(pullRequest.state, of: finding.id, at: pullRequest.mergeDate ?? .now)
            }
            if isMerged {
                cleanUp(finding, mergedIn: pullRequest)
            }
        }
        if pullRequest.state == .open {
            loadDueReviews(at: page)
        }
    }

    /// Apart from the check, so that a slow answer does not delay the next one.
    private func loadDueReviews(at page: URL) {
        guard reviewPace.isDue(page, isWindowVisible: pullRequestPace.isWindowVisible, at: .now) else { return }
        for finding in workspace.findingsWithPullRequest where finding.localFix?.pullRequest == page {
            Task { await loadReviews(of: finding.id) }
        }
    }

    private func cleanUp(_ finding: Finding, mergedIn pullRequest: PullRequest) {
        busyFindingIDs.insert(finding.id)
        Task {
            defer { busyFindingIDs.remove(finding.id) }
            guard let token = try? await gitHub.accessToken() else { return }
            let keepsFix = await fixer.cleanUp(finding, mergedIn: pullRequest, token: token)
            workspace.finishCleanUp(of: finding.id, keepsFix: keepsFix)
        }
    }
}
