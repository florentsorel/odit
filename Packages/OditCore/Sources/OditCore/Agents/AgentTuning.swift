public struct AgentTuning: Codable, Equatable, Sendable {
    public var model: AgentModel.ID?
    public var effort: AgentEffort?

    public init(model: AgentModel.ID? = nil, effort: AgentEffort? = nil) {
        self.model = model
        self.effort = effort
    }

    public var isEmpty: Bool {
        model == nil && effort == nil
    }

    public func completed(by other: AgentTuning) -> AgentTuning {
        AgentTuning(model: model ?? other.model, effort: effort ?? other.effort)
    }

    public func keepingEffort(among efforts: [AgentEffort]) -> AgentTuning {
        AgentTuning(model: model, effort: effort.flatMap { efforts.contains($0) ? $0 : nil })
    }
}
