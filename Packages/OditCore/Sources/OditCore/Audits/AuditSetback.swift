/// What the last automatic audits ran into, which can delay the next one.
public enum AuditSetback: Equatable, Sendable {
    case usageLimit
    case failure
    case repeatedFailures
}
