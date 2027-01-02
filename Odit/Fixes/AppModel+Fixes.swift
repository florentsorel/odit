import Foundation
import OditCore

extension AppModel {
    var canAgentFix: Bool {
        AgentProfile.profile(of: selectedAgentID)?.canFix ?? false
    }

    var canStartFix: Bool {
        currentFix == nil && gitHubSignIn.isSignedIn && canAgentFix
    }

    func startFix(of id: Finding.ID) {
        guard canStartFix, let finding = workspace.finding(id: id) else { return }
        apply(.fixLocally, toFinding: id)
        guard workspace.finding(id: id)?.status == .fixingLocally else { return }
        askNotificationPermission()
        runError = nil
        currentFix = FixRun(finding: finding, start: .now)
        let request = request(for: finding)
        fixTask = Task {
            do {
                workspace.finishFix(of: id, with: try await fix(request))
                tell(.fixReady, of: id)
            } catch {
                workspace.cancelFix(of: id)
                if !Task.isCancelled {
                    runError = AuditError(error)
                    tell(.fixFailed(AuditError(error)), of: id)
                    auditPace.followUsageLimit(in: AuditError(error), at: .now)
                }
            }
            currentFix = nil
        }
    }

    func stopFix() {
        fixTask?.cancel()
    }

    func showCurrentFix() {
        if let currentFix {
            show(currentFix.finding)
        }
    }

    func changes(of finding: Finding) async throws -> [FileDiff] {
        try await fixer.changes(of: finding)
    }

    func discardFix(of finding: Finding) {
        guard busyFindingIDs.insert(finding.id).inserted else { return }
        Task {
            await fixer.discard(finding)
            busyFindingIDs.remove(finding.id)
            apply(.discardFix, toFinding: finding.id)
        }
    }

    func createPullRequest(_ draft: PullRequestDraft, for finding: Finding) async throws(AuditError) {
        guard busyFindingIDs.insert(finding.id).inserted else { return }
        defer { busyFindingIDs.remove(finding.id) }
        do {
            let url = try await fixer.createPullRequest(draft, for: finding, coAuthor: coAuthor(of: finding))
            workspace.finishPullRequest(of: finding.id, at: url)
            planPullRequestCheck()
        } catch {
            throw AuditError(error)
        }
    }

    func coAuthor(of finding: Finding) -> CoAuthor? {
        guard namesAgentInCommits, let fix = finding.localFix else { return nil }
        return CoAuthor(agentID: fix.agentID, model: fix.model)
    }

    func deleteFix(of finding: Finding) {
        if currentFix?.finding.id == finding.id {
            stopFix()
        } else if finding.localFix != nil {
            Task { [fixer] in await fixer.discard(finding) }
        }
    }

    var fixer: Fixer {
        let finder = ExecutableFinder.mac
        return Fixer(finder: finder, runner: MacCommandRunner(finder: finder), folders: fixFolders)
    }

    private func fix(_ request: FixRequest) async throws -> LocalFix {
        try await fixer.fix(request, token: gitHub.accessToken) { [weak self] event in
            await self?.followFix(event)
        }
    }

    func followFix(_ event: AuditEvent) {
        currentFix?.progress.add(event)
    }

    func request(for finding: Finding) -> FixRequest {
        FixRequest(
            finding: finding,
            agentID: selectedAgentID,
            tuning: applied(finding.tuning(of: selectedAgentID), inheriting: inheritedFixTuning(of: finding).tuning),
            language: Self.reportLanguage
        )
    }
}
