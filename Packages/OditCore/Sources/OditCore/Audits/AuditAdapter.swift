struct AuditAdapter: Sendable {
    let arguments: @Sendable (_ schema: String) -> [String]
    let read: @Sendable (CommandResult) throws(AuditError) -> AgentAnswer
}
