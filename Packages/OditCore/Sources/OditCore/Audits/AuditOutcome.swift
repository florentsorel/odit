public struct AuditOutcome: Equatable, Sendable {
    public let commit: String
    public let answer: AgentAnswer<AuditReport>
}
