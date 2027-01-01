public struct FixRequest: Equatable, Sendable {
    public let finding: Finding
    public let agentID: Agent.ID
    public let tuning: AgentTuning
    public let language: String

    public init(finding: Finding, agentID: Agent.ID, tuning: AgentTuning = AgentTuning(), language: String = "English") {
        self.finding = finding
        self.agentID = agentID
        self.tuning = tuning
        self.language = language
    }
}
