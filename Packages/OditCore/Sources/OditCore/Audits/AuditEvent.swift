public enum AuditEvent: Equatable, Sendable {
    case downloaded(commit: String)
    case said(String)
    case read(path: String)
    case searched(pattern: String)
    case startedReport
}
