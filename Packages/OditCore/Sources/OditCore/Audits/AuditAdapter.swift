struct AuditAdapter: Sendable {
    let arguments: @Sendable (_ schema: String) -> [String]
    let events: @Sendable (_ line: String) -> [AuditEvent]
    let read: @Sendable (CommandResult) throws(AuditError) -> AgentAnswer
}
