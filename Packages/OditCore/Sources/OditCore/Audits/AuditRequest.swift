public struct AuditRequest: Equatable, Sendable {
    public let repositoryID: Repository.ID
    public let agentID: Agent.ID
    public let tuning: AgentTuning
    public let language: String
    public let knownFindings: [Finding]
    public let pastSummaries: [String]

    public init(
        repositoryID: Repository.ID,
        agentID: Agent.ID,
        tuning: AgentTuning = AgentTuning(),
        language: String = "English",
        knownFindings: [Finding] = [],
        pastSummaries: [String] = []
    ) {
        self.repositoryID = repositoryID
        self.agentID = agentID
        self.tuning = tuning
        self.language = language
        self.knownFindings = knownFindings
        self.pastSummaries = pastSummaries
    }
}
