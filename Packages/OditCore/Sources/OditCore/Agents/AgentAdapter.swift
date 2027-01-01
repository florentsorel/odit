typealias AuditAdapter = AgentAdapter<AuditReport>
typealias FixAdapter = AgentAdapter<FixReport>

/// How one agent does one kind of work, which ends with a report.
struct AgentAdapter<Report: Decodable & Sendable>: Sendable {
    let arguments: @Sendable (_ schema: String) -> [String]
    let events: @Sendable (_ line: String) -> [AuditEvent]
    let read: @Sendable (CommandResult) throws(AuditError) -> AgentAnswer<Report>
    var sandbox: (@Sendable (AgentFolders) -> Sandbox)?
    /// What an agent has to be told because it cannot list the files or start a command.
    var toolInstructions: String?
}
