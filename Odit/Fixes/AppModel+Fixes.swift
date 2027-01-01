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
        runError = nil
        currentFix = FixRun(finding: finding, start: .now)
        let request = request(for: finding)
        fixTask = Task {
            do {
                workspace.finishFix(of: id, with: try await fix(request))
            } catch {
                workspace.cancelFix(of: id)
                if !Task.isCancelled { runError = AuditError(error) }
            }
            currentFix = nil
        }
    }

    func stopFix() {
        fixTask?.cancel()
    }

    func showCurrentFix() {
        if let currentFix {
            sidebarSelection = .repository(currentFix.finding.repositoryID)
            selectedFindingID = currentFix.finding.id
        }
    }

    func changes(of finding: Finding) async throws -> [FileDiff] {
        try await fixer.changes(of: finding)
    }

    func discardFix(of finding: Finding) {
        deleteFix(of: finding)
        apply(.discardFix, toFinding: finding.id)
    }

    func deleteFix(of finding: Finding) {
        if currentFix?.finding.id == finding.id {
            stopFix()
        } else if finding.localFix != nil {
            Task { [fixer] in await fixer.discard(finding) }
        }
    }

    private var fixer: Fixer {
        let finder = ExecutableFinder.mac
        return Fixer(finder: finder, runner: MacCommandRunner(finder: finder), folders: fixFolders)
    }

    private func fix(_ request: FixRequest) async throws -> LocalFix {
        try await fixer.fix(request, token: gitHub.accessToken()) { [weak self] event in
            await self?.followFix(event)
        }
    }

    private func followFix(_ event: AuditEvent) {
        currentFix?.progress.add(event)
    }

    private func request(for finding: Finding) -> FixRequest {
        FixRequest(
            finding: finding,
            agentID: selectedAgentID,
            tuning: applied(finding.tuning(of: selectedAgentID), inheriting: inheritedFixTuning(of: finding).tuning),
            language: Self.reportLanguage
        )
    }
}
