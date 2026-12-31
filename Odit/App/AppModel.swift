import Foundation
import Observation
import OditCore
import os

@Observable
final class AppModel {
    let accountName: String
    let deviceCode: String
    let agents: [Agent]
    var selectedAgentID: Agent.ID
    var workspace: Workspace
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
    private(set) var gitHubSignIn = GitHubSignIn.signedOut

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let logger = Logger(subsystem: "local.odit.Odit", category: "findings")

    init(
        accountName: String,
        deviceCode: String,
        agents: [Agent],
        selectedAgentID: Agent.ID,
        workspace: Workspace,
        defaults: UserDefaults = .standard
    ) {
        self.accountName = accountName
        self.deviceCode = deviceCode
        self.agents = agents
        self.selectedAgentID = selectedAgentID
        self.workspace = workspace
        self.defaults = defaults
        self.sidebarSelection = defaults.string(forKey: DefaultsKey.sidebarSelection).flatMap(SidebarItem.init(rawValue:))
            ?? .findings(.toTriage)
    }

    var installedAgents: [Agent] {
        agents.filter(\.isInstalled)
    }

    var status: AuditStatus {
        .resolve(
            isSignedIn: gitHubSignIn.isSignedIn,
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

    func startGitHubSignIn() {
        gitHubSignIn = .showingCode
    }

    /// Placeholder until the OAuth device flow exists: no browser opens, the approval arrives by itself.
    func openGitHubForApproval() {
        gitHubSignIn = .waitingForApproval
        Task {
            try? await Task.sleep(for: .seconds(2))
            if gitHubSignIn == .waitingForApproval {
                gitHubSignIn = .signedIn(.browser)
            }
        }
    }

    func signInToGitHub(with method: GitHubSignInMethod) {
        gitHubSignIn = .signedIn(method)
    }

    func signOutOfGitHub() {
        gitHubSignIn = .signedOut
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
