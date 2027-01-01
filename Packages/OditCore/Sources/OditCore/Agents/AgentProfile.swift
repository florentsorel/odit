public struct AgentProfile: Sendable {
    enum ModelSource: Sendable {
        case known([AgentModel])
        case listed(arguments: [String], read: @Sendable (String) -> [AgentModel])
    }

    public let id: Agent.ID
    let command: String
    let models: ModelSource
    let efforts: [AgentEffort]
    let effortArguments: @Sendable (AgentEffort) -> [String]

    public func arguments(for tuning: AgentTuning) -> [String] {
        let model = tuning.model.map { ["--model", $0] } ?? []
        return model + (tuning.effort.map(effortArguments) ?? [])
    }

    /// A repository can inherit an effort that its own model does not have, so the effort is checked last.
    public func tuning(of repository: AgentTuning, settings: AgentTuning, models: [AgentModel]) -> AgentTuning {
        let tuning = repository.completed(by: settings)
        return tuning.keepingEffort(among: efforts(forModel: tuning.model, in: models))
    }

    public func efforts(forModel id: AgentModel.ID?, in models: [AgentModel]) -> [AgentEffort] {
        models.first { $0.id == id }?.efforts ?? efforts
    }
}
