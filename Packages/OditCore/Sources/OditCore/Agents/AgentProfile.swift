public struct AgentProfile: Sendable {
    enum ModelSource: Sendable {
        case known([AgentModel])
        case listed(
            arguments: [String],
            input: String = "",
            read: @Sendable (String) -> [AgentModel],
            otherwise: [AgentModel] = []
        )
    }

    public let id: Agent.ID
    let command: String
    let signature: AgentSignature
    let models: ModelSource
    let efforts: [AgentEffort]
    let effortArguments: @Sendable (AgentEffort) -> [String]
    var audit: AuditAdapter?
    var fix: FixAdapter?

    public var canAudit: Bool {
        audit != nil
    }

    public var canFix: Bool {
        fix != nil
    }

    public func arguments(for tuning: AgentTuning) -> [String] {
        let model = tuning.model.map { ["--model", $0] } ?? []
        return model + (tuning.effort.map(effortArguments) ?? [])
    }

    /// The inherited effort may not exist for the chosen model, so the effort is checked last.
    public func tuning(_ chosen: AgentTuning, inheriting inherited: AgentTuning, models: [AgentModel]) -> AgentTuning {
        let tuning = chosen.completed(by: inherited)
        return tuning.keepingEffort(among: efforts(forModel: tuning.model, in: models))
    }

    public func efforts(forModel id: AgentModel.ID?, in models: [AgentModel]) -> [AgentEffort] {
        models.first { $0.id == id }?.efforts ?? efforts
    }
}
