import AppKit
import OditCore

extension AppModel {
    var tuning: AgentTuning {
        get { agentTunings[selectedAgentID] ?? AgentTuning() }
        set { agentTunings[selectedAgentID] = newValue.isEmpty ? nil : newValue }
    }

    var usesAuditTuningForFixes: Bool {
        get { fixTunings[selectedAgentID] == nil }
        set { fixTunings[selectedAgentID] = newValue ? nil : tuning }
    }

    var fixTuning: AgentTuning {
        get { fixTunings[selectedAgentID] ?? tuning }
        set { fixTunings[selectedAgentID] = newValue }
    }

    var selectedAgentModels: [AgentModel] {
        agentModels[selectedAgentID] ?? []
    }

    func keepAgentsUpToDate() {
        detectAgents()
        Task {
            let returns = NotificationCenter.default.notifications(named: NSApplication.didBecomeActiveNotification)
            for await _ in returns.map({ _ in }) {
                detectAgents()
            }
        }
    }

    /// An agent updated while Odit runs can have new versions.
    func reloadSelectedAgentModels() async {
        let id = selectedAgentID
        guard let profile = AgentProfile.profile(of: id) else { return }
        let models = await Self.modelLoader(finder: .mac).models(of: profile)
        if !models.isEmpty {
            agentModels[id] = models
        }
    }

    func efforts(forModel id: AgentModel.ID?) -> [AgentEffort] {
        AgentProfile.profile(of: selectedAgentID)?.efforts(forModel: id, in: selectedAgentModels) ?? []
    }

    func modelName(_ id: AgentModel.ID) -> String {
        selectedAgentModels.first { $0.id == id }?.fullName ?? id
    }

    func changing(_ tuning: AgentTuning, toModel id: AgentModel.ID?, inherited: AgentTuning) -> AgentTuning {
        AgentTuning(model: id, effort: tuning.effort)
            .keepingEffort(among: efforts(forModel: id ?? inherited.model))
    }

    subscript(fixTuningOf id: Finding.ID) -> AgentTuning {
        get { workspace.finding(id: id)?.tuning(of: selectedAgentID) ?? AgentTuning() }
        set { workspace.setTuning(newValue, of: selectedAgentID, forFinding: id) }
    }

    func inheritedFixTuning(of finding: Finding) -> InheritedTuning {
        guard usesAuditTuningForFixes else { return .settings(fixTuning) }
        guard let repository = workspace.repository(id: finding.repositoryID) else {
            return .settings(tuning)
        }
        return .repository(applied(repository.tuning(of: selectedAgentID), inheriting: tuning))
    }

    func applied(_ chosen: AgentTuning, inheriting inherited: AgentTuning) -> AgentTuning {
        AgentProfile.profile(of: selectedAgentID)?
            .tuning(chosen, inheriting: inherited, models: selectedAgentModels) ?? AgentTuning()
    }

    private func detectAgents() {
        let finder = ExecutableFinder.mac
        agents = Agent.detected(by: finder)
        isGitHubCommandLineInstalled = finder.path(of: InstalledGitHubCommandLine.command) != nil
        selectedAgentID = Agent.preferredID(in: agents, current: selectedAgentID) ?? selectedAgentID
        loadMissingModels(with: Self.modelLoader(finder: finder))
    }

    private static func modelLoader(finder: ExecutableFinder) -> AgentModelLoader {
        AgentModelLoader(finder: finder, runner: MacCommandRunner(finder: finder))
    }

    private func loadMissingModels(with loader: AgentModelLoader) {
        for agent in agents where agent.isInstalled && modelsAreMissing(for: agent.id) {
            guard let profile = AgentProfile.profile(of: agent.id) else { continue }
            Task { agentModels[agent.id] = await loader.models(of: profile) }
        }
    }

    private func modelsAreMissing(for id: Agent.ID) -> Bool {
        agentModels[id]?.isEmpty ?? true
    }
}
