import Foundation
import OditCore
import os

extension AppModel {
    func unansweredThreads(of finding: Finding) -> [ReviewThread] {
        guard let fix = finding.localFix, fix.pullRequest != nil else { return [] }
        return (reviewThreads[finding.id] ?? []).filter { !fix.isAnswered($0) }
    }

    func loadReviews(of id: Finding.ID) async {
        guard let page = workspace.finding(id: id)?.localFix?.pullRequest, !reviewPace.isPaused(at: .now) else { return }
        reviewPace.start(page, at: .now)
        do {
            let threads = try await gitHub.reviewThreads(at: page)
            if reviewThreads[id] != threads {
                reviewThreads[id] = threads
            }
            tellNewComments(threads, of: id)
        } catch {
            reviewPace.fail(with: GitHubError(error), at: .now)
            Logger(subsystem: "local.odit.Odit", category: "reviews")
                .error("The reviews of \(id) were not read: \(String(describing: error))")
        }
    }

    private func tellNewComments(_ threads: [ReviewThread], of id: Finding.ID) {
        guard workspace.learn(threads, of: id, login: gitHubSignIn.login), let finding = workspace.finding(id: id) else { return }
        tell(.reviewComments(count: unansweredThreads(of: finding).count), of: id)
    }

    func unsentChanges(of finding: Finding) async throws(AuditError) -> [FileDiff] {
        do {
            let changes = try await fixer.unsentChanges(of: finding)
            if reviewErrors[finding.id]?.isForeignRepository == true {
                reviewErrors[finding.id] = nil
            }
            if changes.isEmpty, !busyFindingIDs.contains(finding.id) {
                workspace.forgetUnfinishedAnswer(of: finding.id)
            }
            return changes
        } catch {
            throw AuditError(error)
        }
    }

    func forgetEmptyAnswers() {
        for finding in workspace.findings where finding.localFix?.hasUnfinishedAnswer == true {
            Task { _ = try? await unsentChanges(of: finding) }
        }
    }

    func startReviewFix(of finding: Finding, for threads: [ReviewThread]) {
        guard canStartFix, !threads.isEmpty, busyFindingIDs.insert(finding.id).inserted else { return }
        askNotificationPermission()
        reviewErrors[finding.id] = nil
        currentFix = FixRun(finding: finding, start: .now)
        let request = ReviewRequest(fix: request(for: finding), threads: threads)
        fixTask = Task {
            do {
                workspace.finishReviewFix(of: finding.id, with: try await fix(request))
                tell(.answerReady, of: finding.id)
            } catch {
                await forgetAnswer(to: finding)
                if !Task.isCancelled {
                    reviewErrors[finding.id] = AuditError(error)
                    tell(.answerFailed(AuditError(error)), of: finding.id)
                    auditPace.followUsageLimit(in: AuditError(error), at: .now)
                }
            }
            busyFindingIDs.remove(finding.id)
            currentFix = nil
        }
    }

    func pushReviewFix(of finding: Finding, title: String) {
        guard busyFindingIDs.insert(finding.id).inserted else { return }
        reviewErrors[finding.id] = nil
        Task {
            do {
                try await fixer.pushChanges(of: finding, title: title, coAuthor: reviewCoAuthor(of: finding))
                workspace.finishReviewPush(of: finding.id)
            } catch {
                reviewErrors[finding.id] = AuditError(error)
            }
            busyFindingIDs.remove(finding.id)
        }
    }

    func discardReviewFix(of finding: Finding) {
        guard busyFindingIDs.insert(finding.id).inserted else { return }
        reviewErrors[finding.id] = nil
        Task {
            do {
                try await fixer.discardUnsentChanges(of: finding)
                workspace.discardReviewFix(of: finding.id)
            } catch {
                reviewErrors[finding.id] = AuditError(error)
            }
            busyFindingIDs.remove(finding.id)
        }
    }

    /// Without an agent, the changes were made by the person.
    func reviewCoAuthor(of finding: Finding) -> CoAuthor? {
        guard namesAgentInCommits, let fix = finding.localFix?.reviewFix else { return nil }
        return CoAuthor(agentID: fix.agentID, model: fix.model)
    }

    private func fix(_ request: ReviewRequest) async throws -> ReviewFix {
        try await fixer.fix(request, token: gitHub.accessToken) { [weak self] event in
            await self?.followReviewFix(event, of: request.fix.finding.id)
        }
    }

    /// What could not be removed stays marked as unfinished. In a task of its own: in a stopped one, git would stop at
    /// once.
    private func forgetAnswer(to finding: Finding) async {
        let changes = await Task { [fixer] in try? await fixer.unsentChanges(of: finding) }.value
        if changes?.isEmpty == true {
            workspace.discardReviewFix(of: finding.id)
        }
    }

    /// The agent starts right after the download, once it is sure that the person has no change of their own there.
    private func followReviewFix(_ event: AuditEvent, of id: Finding.ID) {
        if case .downloaded = event {
            workspace.startReviewFix(of: id)
        }
        followFix(event)
    }
}
