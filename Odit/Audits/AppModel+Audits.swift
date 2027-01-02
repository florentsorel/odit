import AppKit
import OditCore

extension AppModel {
    private static let auditFolder = FileManager.default.temporaryDirectory
        .appending(path: Bundle.main.bundleIdentifier ?? "Odit")
        .appending(path: "Audit")

    var canAgentAudit: Bool {
        AgentProfile.profile(of: selectedAgentID)?.canAudit ?? false
    }

    var statusTitle: LocalizedStringResource {
        if status == .auditing, let currentAudit {
            "Auditing \(currentAudit.repository.name)…"
        } else {
            status.title
        }
    }

    func isAuditing(_ target: RepositoryTarget) -> Bool {
        currentAudit != nil && currentAudit?.repository.id == repository(for: target)?.id
    }

    func canAudit(_ target: RepositoryTarget) -> Bool {
        canStartAudit && repository(for: target)?.isIncluded == true
    }

    var canAuditNextRepository: Bool {
        canStartAudit && nextRepository() != nil
    }

    func auditNow(_ target: RepositoryTarget, model: AgentModel.ID? = nil) {
        if canAudit(target), let repository = repository(for: target) {
            start(repository, model: model)
        }
    }

    func showCurrentAudit() {
        if let currentAudit {
            sidebarSelection = .repository(currentAudit.repository.id)
            repositoryTab = .findings
        }
    }

    func finishedAudit(of repositoryID: Repository.ID) -> FinishedAudit? {
        finishedAudit?.run.repository.id == repositoryID ? finishedAudit : nil
    }

    func auditNextRepository() {
        if canStartAudit, let repository = nextRepository() {
            start(repository)
        }
    }

    func stopAudit() {
        auditTask?.cancel()
    }

    func stopRunsWhenQuitting() {
        NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification,
            object: nil,
            queue: nil
        ) { _ in
            MainActor.assumeIsolated {
                self.stopAudit()
                self.stopFix()
                RunningCommands.shared.stopAll()
                try? FileManager.default.removeItem(at: Self.auditFolder)
            }
        }
    }

    private var canStartAudit: Bool {
        currentAudit == nil && gitHubSignIn.isSignedIn && canAgentAudit
    }

    private func nextRepository() -> Repository? {
        var generator = SystemRandomNumberGenerator()
        return workspace.nextRepository(using: &generator)
    }

    private func start(_ repository: Repository, model: AgentModel.ID? = nil) {
        let run = AuditRun(repository: repository, start: .now)
        runError = nil
        finishedAudit = nil
        currentAudit = run
        repositoryTab = .findings
        let request = request(for: repository, model: model)
        auditTask = Task {
            do {
                let findingCount = try await audit(request)
                finishedAudit = FinishedAudit(run: currentAudit ?? run, end: .now, findingCount: findingCount)
            } catch {
                if !Task.isCancelled { runError = AuditError(error) }
            }
            currentAudit = nil
        }
    }

    private func audit(_ request: AuditRequest) async throws -> Int {
        let finder = ExecutableFinder.mac
        let auditor = Auditor(finder: finder, runner: MacCommandRunner(finder: finder), folder: Self.auditFolder)
        let outcome = try await auditor.audit(request, token: gitHub.accessToken) { [weak self] event in
            await self?.follow(event)
        }
        return workspace.record(outcome, of: request, at: .now)
    }

    private func follow(_ event: AuditEvent) {
        currentAudit?.progress.add(event)
    }

    private func request(for repository: Repository, model: AgentModel.ID?) -> AuditRequest {
        let usual = applied(repository.tuning(of: selectedAgentID), inheriting: tuning)
        return workspace.auditRequest(
            for: repository.id,
            agentID: selectedAgentID,
            tuning: applied(AgentTuning(model: model), inheriting: usual),
            language: Self.reportLanguage
        )
    }

    static var reportLanguage: String {
        let code = Bundle.main.preferredLocalizations.first ?? "en"
        return Locale(identifier: "en").localizedString(forLanguageCode: code) ?? "English"
    }
}
