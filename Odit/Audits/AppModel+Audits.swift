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

    func auditNow(_ target: RepositoryTarget) {
        if canAudit(target), let repository = repository(for: target) {
            start(repository)
        }
    }

    func auditNextRepository() {
        if canStartAudit, let repository = nextRepository() {
            start(repository)
        }
    }

    func stopAudit() {
        auditTask?.cancel()
    }

    func stopAuditWhenQuitting() {
        NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification,
            object: nil,
            queue: nil
        ) { _ in
            MainActor.assumeIsolated {
                self.stopAudit()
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

    private func start(_ repository: Repository) {
        auditError = nil
        currentAudit = AuditRun(repository: repository, start: .now)
        let request = request(for: repository)
        auditTask = Task {
            do {
                try await audit(request)
            } catch {
                if !Task.isCancelled { auditError = AuditError(error) }
            }
            currentAudit = nil
        }
    }

    private func audit(_ request: AuditRequest) async throws {
        let finder = ExecutableFinder.mac
        let auditor = Auditor(finder: finder, runner: MacCommandRunner(finder: finder), folder: Self.auditFolder)
        let outcome = try await auditor.audit(request, token: gitHub.accessToken())
        workspace.record(outcome, of: request, at: .now)
    }

    private func request(for repository: Repository) -> AuditRequest {
        workspace.auditRequest(
            for: repository.id,
            agentID: selectedAgentID,
            tuning: applied(repository.tuning(of: selectedAgentID), inheriting: tuning),
            language: Self.reportLanguage
        )
    }

    private static var reportLanguage: String {
        let code = Bundle.main.preferredLocalizations.first ?? "en"
        return Locale(identifier: "en").localizedString(forLanguageCode: code) ?? "English"
    }
}
