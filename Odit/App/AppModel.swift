import Foundation
import Observation
import OditCore
import os

@Observable
final class AppModel {
    var agents: [Agent]
    var agentModels: [Agent.ID: [AgentModel]] = [:]
    var isGitHubCommandLineInstalled = false
    var selectedAgentID: Agent.ID {
        didSet {
            defaults.set(selectedAgentID, forKey: DefaultsKey.selectedAgentID)
            if selectedAgentID != oldValue {
                auditPace.forgetFailures()
                notifier.withdraw(AuditsStop.failuresNoticeID)
            }
        }
    }
    var agentTunings: [Agent.ID: AgentTuning] {
        didSet { defaults.save(agentTunings, forKey: DefaultsKey.agentTunings) }
    }
    /// An agent without an entry uses the same model and effort for the fixes as for the audits.
    var fixTunings: [Agent.ID: AgentTuning] {
        didSet { defaults.save(fixTunings, forKey: DefaultsKey.fixTunings) }
    }
    var workspace: Workspace {
        didSet {
            if workspace.choices != oldValue.choices {
                sidebarSelection = workspace.reachable(sidebarSelection)
            }
            saveWorkspace()
        }
    }
    var schedule: Schedule {
        didSet { defaults.save(schedule, forKey: DefaultsKey.schedule) }
    }
    var isPaused: Bool {
        didSet { defaults.set(isPaused, forKey: DefaultsKey.isPaused) }
    }
    var isSetUp: Bool {
        didSet { defaults.set(isSetUp, forKey: DefaultsKey.hasCompletedOnboarding) }
    }
    var auditPace: AuditPace {
        didSet { defaults.save(auditPace, forKey: DefaultsKey.auditPace) }
    }
    var isLowPowerModeEnabled = ProcessInfo.processInfo.isLowPowerModeEnabled
    /// The last launch, wake or change of what decides the next audit.
    var auditConditionsDate = Date.now
    /// The status depends on the time, and a view does not know that it passes.
    var auditStatusDate = Date.now
    var namesAgentInCommits: Bool {
        didSet { defaults.set(namesAgentInCommits, forKey: DefaultsKey.namesAgentInCommits) }
    }
    var sendsNotifications: Bool {
        didSet {
            notifier.isEnabled = sendsNotifications
            defaults.set(sendsNotifications, forKey: DefaultsKey.sendsNotifications)
        }
    }
    /// A window to open from outside of the views, such as after a click on a notification.
    var windowRequest: AppWindow?
    var settingsTab = SettingsTab.general
    var findingPendingRejection: Finding?
    var findingsPendingDeletion: [Finding] = []
    var findingPendingDiscard: Finding?
    var findingPendingPullRequest: Finding?
    var selectedFindingIDs: Set<Finding.ID> = []
    var sidebarSelection: SidebarItem? {
        didSet {
            guard sidebarSelection != oldValue else { return }
            selectedFindingIDs = []
            repositoryTab = .findings
            defaults.set(sidebarSelection?.rawValue, forKey: DefaultsKey.sidebarSelection)
            forgetSeenFindings()
        }
    }
    var gitHubSignIn: GitHubSignIn
    var gitHubError: GitHubError?
    var isLoadingRepositories = false
    var currentAudit: AuditRun?
    var finishedAudits: [Repository.ID: FinishedAudit] = [:]
    var currentFix: FixRun?
    /// The files of their fix are being deleted or sent: no other action can start on them.
    var busyFindingIDs: Set<Finding.ID> = []
    /// The remarks of the open pull requests, as GitHub gave them last.
    var reviewThreads: [Finding.ID: [ReviewThread]] = [:]
    var reviewErrors: [Finding.ID: AuditError] = [:]
    var repositoryTab = RepositoryTab.findings {
        didSet {
            guard repositoryTab != oldValue else { return }
            selectedFindingIDs = []
            forgetSeenFindings()
        }
    }
    var runError: AuditError?

    @ObservationIgnored let notifier: Notifier
    @ObservationIgnored var frontWindow: AppWindow?
    @ObservationIgnored let gitHub: GitHubSession
    @ObservationIgnored var gitHubTask: Task<Void, Never>?
    @ObservationIgnored var signOutTask: Task<Void, Never>?
    @ObservationIgnored var auditTask: Task<Void, Never>?
    @ObservationIgnored var nextAuditTask: Task<Void, Never>?
    @ObservationIgnored var isMacAsleep = false
    @ObservationIgnored var pullRequestPace = PullRequestPace()
    @ObservationIgnored var reviewPace = ReviewPace()
    @ObservationIgnored var pullRequestTask: Task<Void, Never>?
    @ObservationIgnored var isCheckingPullRequests = false
    @ObservationIgnored var fixTask: Task<Void, Never>?
    @ObservationIgnored let fixFolders: FixFolders
    @ObservationIgnored private var workspaceSaver: WorkspaceSaver
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let logger = Logger(subsystem: "local.odit.Odit", category: "findings")

    init(
        agents: [Agent],
        selectedAgentID: Agent.ID = "",
        workspace: Workspace,
        gitHub: GitHubSession,
        gitHubSignIn: GitHubSignIn = .signedOut,
        historyStore: (any AuditHistoryStore)? = nil,
        fixFolders: FixFolders,
        noticeCenter: (any NoticeCenter)? = nil,
        defaults: UserDefaults = .standard
    ) {
        let sendsNotifications = defaults.object(forKey: DefaultsKey.sendsNotifications) as? Bool ?? true
        self.agents = agents
        self.selectedAgentID = selectedAgentID
        self.agentTunings = defaults.value([Agent.ID: AgentTuning].self, forKey: DefaultsKey.agentTunings) ?? [:]
        self.fixTunings = defaults.value([Agent.ID: AgentTuning].self, forKey: DefaultsKey.fixTunings) ?? [:]
        self.schedule = defaults.value(Schedule.self, forKey: DefaultsKey.schedule) ?? Schedule()
        self.isPaused = defaults.bool(forKey: DefaultsKey.isPaused)
        self.isSetUp = defaults.bool(forKey: DefaultsKey.hasCompletedOnboarding)
        self.auditPace = defaults.value(AuditPace.self, forKey: DefaultsKey.auditPace) ?? AuditPace(audits: workspace.audits)
        self.namesAgentInCommits = defaults.object(forKey: DefaultsKey.namesAgentInCommits) as? Bool ?? true
        self.sendsNotifications = sendsNotifications
        self.notifier = Notifier(center: noticeCenter, isEnabled: sendsNotifications)
        self.workspace = workspace
        self.gitHub = gitHub
        self.gitHubSignIn = gitHubSignIn
        self.workspaceSaver = WorkspaceSaver(saved: workspace, historyStore: historyStore) { choices in
            defaults.save(choices, forKey: DefaultsKey.repositoryChoices)
        }
        self.fixFolders = fixFolders
        self.defaults = defaults
        let savedSelection = defaults.string(forKey: DefaultsKey.sidebarSelection).flatMap(SidebarItem.init(rawValue:))
        self.sidebarSelection = workspace.reachable(savedSelection ?? .findings(.toTriage))
    }

    /// An action other than a deletion is about one finding only.
    func findingID(for target: FindingTarget) -> Finding.ID? {
        let ids = findingIDs(for: target)
        return ids.count == 1 ? ids.first : nil
    }

    func findingIDs(for target: FindingTarget) -> Set<Finding.ID> {
        switch target {
        case .selection: selectedFindingIDs
        case .finding(let id): [id]
        case .findings(let ids): ids
        }
    }

    func repository(for target: RepositoryTarget) -> Repository? {
        switch target {
        case .selection:
            if case .repository(let id) = sidebarSelection { workspace.repository(id: id) } else { nil }
        case .repository(let id):
            workspace.repository(id: id)
        }
    }

    subscript(isIncluded target: RepositoryTarget) -> Bool {
        get { repository(for: target)?.isIncluded ?? false }
        set { update(target) { $0.isIncluded = newValue } }
    }

    subscript(modeOf target: RepositoryTarget) -> AuditMode {
        get { repository(for: target)?.mode ?? .automatic }
        set { update(target) { $0.mode = newValue } }
    }

    subscript(isPriority target: RepositoryTarget) -> Bool {
        get { repository(for: target)?.isPriority ?? false }
        set { update(target) { $0.isPriority = newValue } }
    }

    subscript(tuningOf target: RepositoryTarget) -> AgentTuning {
        get { repository(for: target)?.tuning(of: selectedAgentID) ?? AgentTuning() }
        set { update(target) { $0.setTuning(newValue, of: selectedAgentID) } }
    }

    func isQueued(_ target: RepositoryTarget) -> Bool {
        queuePosition(of: target) != nil
    }

    func queuePosition(of target: RepositoryTarget) -> Int? {
        repository(for: target).flatMap { workspace.queuePosition(of: $0.id) }
    }

    func toggleQueue(for target: RepositoryTarget) {
        if let repository = repository(for: target) {
            workspace.toggleQueue(for: repository.id)
        }
    }

    private func update(_ target: RepositoryTarget, _ change: (inout Repository) -> Void) {
        if let repository = repository(for: target) {
            workspace.updateRepository(id: repository.id, change)
        }
    }

    func perform(_ action: FindingAction, on target: FindingTarget) {
        guard let id = findingID(for: target) else { return }
        switch action {
        case .reject: findingPendingRejection = workspace.finding(id: id)
        case .discardFix: findingPendingDiscard = workspace.finding(id: id)
        case .createPullRequest: findingPendingPullRequest = workspace.finding(id: id)
        case .fixLocally: startFix(of: id)
        default: apply(action, toFinding: id)
        }
    }

    func reject(_ id: Finding.ID, reason: String) {
        apply(.reject, reason: reason, toFinding: id)
    }

    /// The Delete key does not go through the button, and the agent or git can start while the person confirms.
    func canDelete(_ ids: Set<Finding.ID>) -> Bool {
        !ids.isEmpty && ids.isDisjoint(with: busyFindingIDs)
    }

    func requestDeletion(of target: FindingTarget) {
        let ids = findingIDs(for: target)
        guard canDelete(ids) else { return }
        findingsPendingDeletion = workspace.findings.filter { ids.contains($0.id) }
    }

    func delete(_ findings: [Finding]) {
        let ids = Set(findings.map(\.id))
        guard canDelete(ids) else { return }
        selectedFindingIDs.subtract(ids)
        for finding in workspace.findings where ids.contains(finding.id) {
            deleteFix(of: finding)
        }
        workspace.deleteFindings(ids: ids)
    }

    private func saveWorkspace() {
        do {
            try workspaceSaver.save(workspace)
        } catch {
            logger.error("The findings were not saved: \(String(describing: error))")
            runError = .notSaved
        }
    }

    func apply(_ action: FindingAction, reason: String = "", toFinding id: Finding.ID) {
        do {
            try workspace.apply(action, reason: reason, toFinding: id)
        } catch {
            logger.error("Action \(String(describing: action)) refused on \(id): \(String(describing: error))")
        }
    }
}
