import AppKit
import OditCore

extension AppModel {
    var tuning: AgentTuning {
        get { agentTunings[selectedAgentID] ?? AgentTuning() }
        set { agentTunings[selectedAgentID] = newValue.isEmpty ? nil : newValue }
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

    func efforts(forModel id: AgentModel.ID?) -> [AgentEffort] {
        AgentProfile.profile(of: selectedAgentID)?.efforts(forModel: id, in: selectedAgentModels) ?? []
    }

    private func detectAgents() {
        let finder = ExecutableFinder.mac
        agents = Agent.detected(by: finder)
        isGitHubCommandLineInstalled = finder.path(of: InstalledGitHubCommandLine.command) != nil
        selectedAgentID = Agent.preferredID(in: agents, current: selectedAgentID) ?? selectedAgentID
        loadMissingModels(with: AgentModelLoader(finder: finder, runner: MacCommandRunner(finder: finder)))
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
