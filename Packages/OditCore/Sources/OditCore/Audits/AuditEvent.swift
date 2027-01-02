public enum AuditEvent: Equatable, Sendable {
    case downloaded(commit: String)
    case said(String)
    /// A piece of a sentence, from an agent that sends its text while it writes it.
    case continued(String)
    case read(path: String)
    case searched(pattern: String)
    case edited(path: String)
    /// What an agent that reads with commands asked for. The command may have been refused.
    case ran(command: String)
    case startedReport
}
