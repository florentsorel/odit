struct AuditAdapter: Sendable {
    let arguments: @Sendable (_ schema: String) -> [String]
    let events: @Sendable (_ line: String) -> [AuditEvent]
    let read: @Sendable (CommandResult) throws(AuditError) -> AgentAnswer
    var sandbox: (@Sendable (AuditFolders) -> Sandbox)?
    /// What an agent has to be told because it cannot list the files or start a command.
    var toolInstructions: String?
}
