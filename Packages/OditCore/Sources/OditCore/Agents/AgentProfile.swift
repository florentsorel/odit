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

    public func efforts(forModel id: AgentModel.ID?, in models: [AgentModel]) -> [AgentEffort] {
        models.first { $0.id == id }?.efforts ?? efforts
    }
}
