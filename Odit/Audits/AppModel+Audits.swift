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

    var statusNote: LocalizedStringResource? {
        status.note(lastFailure: workspace.failedAudits.last)
    }

    func isAuditing(_ target: RepositoryTarget) -> Bool {
        currentAudit != nil && currentAudit?.repository.id == repository(for: target)?.id
    }

    func canAudit(_ target: RepositoryTarget) -> Bool {
        canStartAudit && repository(for: target)?.isIncluded == true
    }

    var canAuditNextRepository: Bool {
        canStartAudit && workspace.hasNextRepository
    }

    func auditNow(_ target: RepositoryTarget, model: AgentModel.ID? = nil) {
        if canAudit(target), let repository = repository(for: target) {
            startByHand(repository, model: model)
        }
    }

    func showCurrentAudit() {
        if let currentAudit {
            sidebarSelection = .repository(currentAudit.repository.id)
            repositoryTab = .findings
        }
    }

    func auditNextRepository() {
        if canStartAudit, let repository = nextRepository() {
            startByHand(repository)
        }
    }

    /// Nobody asked for it now, so it changes nothing of what the person looks at.
    func startAutomaticAudit() {
        if canStartAudit, let repository = nextRepository() {
            start(repository, isAutomatic: true)
        }
    }

    func stopAudit() {
        guard currentAudit != nil else { return }
        auditPace.stop(at: .now)
        auditTask?.cancel()
    }

    func stopRunsWhenQuitting() {
        onSystemEvent(NSApplication.willTerminateNotification, from: .default) { model in
            model.auditTask?.cancel()
            model.stopFix()
            RunningCommands.shared.stopAll()
            try? FileManager.default.removeItem(at: Self.auditFolder)
        }
    }

    private var canStartAudit: Bool {
        currentAudit == nil && gitHubSignIn.isSignedIn && canAgentAudit
    }

    private func nextRepository() -> Repository? {
        var generator = SystemRandomNumberGenerator()
        return workspace.nextRepository(after: auditPace.lastRepositoryID, at: .now, using: &generator)
    }

    private func startByHand(_ repository: Repository, model: AgentModel.ID? = nil) {
        askNotificationPermission()
        runError = nil
        repositoryTab = .findings
        start(repository, model: model, isAutomatic: false)
    }

    private func start(_ repository: Repository, model: AgentModel.ID? = nil, isAutomatic: Bool) {
        let run = AuditRun(repository: repository, start: .now, isAutomatic: isAutomatic)
        finishedAudits[repository.id] = nil
        currentAudit = run
        auditPace.start(repository.id, isAutomatic: isAutomatic, at: run.start)
        let request = request(for: repository, model: model)
        auditTask = Task {
            do {
                finish(run, with: try await withoutAppNap { try await self.audit(request) })
            } catch {
                if !Task.isCancelled { fail(run, of: request, with: AuditError(error)) }
            }
            currentAudit = nil
        }
    }

    private func finish(_ run: AuditRun, with newFindings: [Finding]) {
        auditPace.succeed()
        notifier.withdraw(AuditsStop.failuresNoticeID)
        finishedAudits[run.repository.id] = FinishedAudit(
            run: currentAudit ?? run,
            end: .now,
            findingCount: newFindings.count
        )
        if run.isAutomatic { tell(.newFindings(newFindings, in: run.repository.id)) }
    }

    private func fail(_ run: AuditRun, of request: AuditRequest, with error: AuditError) {
        let hadFailedTooOften = auditPace.hasFailedTooOften
        auditPace.fail(with: error, isAutomatic: run.isAutomatic, at: .now)
        workspace.recordFailure(error, of: request, at: .now)
        if auditPace.hasFailedTooOften, !hadFailedTooOften, let failure = workspace.failedAudits.last {
            tell(.auditsStopped(.repeatedFailures(last: failure)))
        }
        if !run.isAutomatic { runError = error }
        if case .gitHub(let error) = error, error.endsSignIn { handleFailure(error) }
    }

    /// The Mac can still sleep: only the app is kept from being slowed down.
    private func withoutAppNap<Result>(_ work: () async throws -> Result) async rethrows -> Result {
        let activity = ProcessInfo.processInfo.beginActivity(
            options: .userInitiatedAllowingIdleSystemSleep,
            reason: "Auditing a repository"
        )
        defer { ProcessInfo.processInfo.endActivity(activity) }
        return try await work()
    }

    private func audit(_ request: AuditRequest) async throws -> [Finding] {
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
