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
        didSet { defaults.set(selectedAgentID, forKey: DefaultsKey.selectedAgentID) }
    }
    var agentTunings: [Agent.ID: AgentTuning] {
        didSet { defaults.set(try? JSONEncoder().encode(agentTunings), forKey: DefaultsKey.agentTunings) }
    }
    var workspace: Workspace {
        didSet {
            if workspace.choices != oldValue.choices {
                choicesStore.save(workspace.choices)
                sidebarSelection = workspace.reachable(sidebarSelection)
            }
        }
    }
    var schedule = Schedule()
    var isPaused = false
    var findingPendingRejection: Finding?
    var selectedFindingID: Finding.ID?
    var sidebarSelection: SidebarItem? {
        didSet {
            guard sidebarSelection != oldValue else { return }
            selectedFindingID = nil
            defaults.set(sidebarSelection?.rawValue, forKey: DefaultsKey.sidebarSelection)
        }
    }
    private(set) var isAuditing = false
    var gitHubSignIn: GitHubSignIn
    var gitHubError: GitHubError?
    var isLoadingRepositories = false

    @ObservationIgnored let gitHub: GitHubSession
    @ObservationIgnored var gitHubTask: Task<Void, Never>?
    @ObservationIgnored private let choicesStore: RepositoryChoicesStore
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let logger = Logger(subsystem: "local.odit.Odit", category: "findings")

    init(
        agents: [Agent],
        selectedAgentID: Agent.ID = "",
        workspace: Workspace,
        gitHub: GitHubSession,
        gitHubSignIn: GitHubSignIn = .signedOut,
        defaults: UserDefaults = .standard
    ) {
        self.agents = agents
        self.selectedAgentID = selectedAgentID
        self.agentTunings = defaults.data(forKey: DefaultsKey.agentTunings)
            .flatMap { try? JSONDecoder().decode([Agent.ID: AgentTuning].self, from: $0) } ?? [:]
        self.workspace = workspace
        self.gitHub = gitHub
        self.gitHubSignIn = gitHubSignIn
        self.choicesStore = RepositoryChoicesStore(defaults: defaults)
        self.defaults = defaults
        let savedSelection = defaults.string(forKey: DefaultsKey.sidebarSelection).flatMap(SidebarItem.init(rawValue:))
        self.sidebarSelection = workspace.reachable(savedSelection ?? .findings(.toTriage))
    }

    var status: AuditStatus {
        .resolve(
            isSignedIn: gitHubSignIn.isSignedIn || gitHubSignIn == .connecting,
            isAuditing: isAuditing,
            isPaused: isPaused,
            frequency: schedule.frequency
        )
    }

    func findingID(for target: FindingTarget) -> Finding.ID? {
        switch target {
        case .selection: selectedFindingID
        case .finding(let id): id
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
        repository(for: target).map { workspace.isQueued($0.id) } ?? false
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
        if action == .reject {
            findingPendingRejection = workspace.finding(id: id)
        } else {
            apply(action, reason: "", toFinding: id)
        }
    }

    func reject(_ id: Finding.ID, reason: String) {
        apply(.reject, reason: reason, toFinding: id)
    }

    private func apply(_ action: FindingAction, reason: String, toFinding id: Finding.ID) {
        do {
            try workspace.apply(action, reason: reason, toFinding: id)
        } catch {
            logger.error("Action \(String(describing: action)) refused on \(id): \(String(describing: error))")
        }
    }

    /// Placeholder until the engine exists: the audit only shows its status for a moment.
    func auditNow() {
        guard !isAuditing else { return }
        isAuditing = true
        Task {
            try? await Task.sleep(for: .seconds(3))
            isAuditing = false
        }
    }
}
