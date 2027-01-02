import Foundation

/// What Odit does now about the audits, or why the next one does not start.
public enum AuditStatus: Equatable, Sendable {
    case disconnected
    case connecting
    case auditing
    case settingUp
    case paused
    case onlyOnRequest
    case agentNotSupported
    case agentNotFound
    case noRepository
    case lowPowerMode
    case waitingForFix
    case dailyLimitReached(until: Date)
    case planned(Date, after: AuditSetback?)

    /// When the answer changes even if nothing else does.
    public var nextDate: Date? {
        switch self {
        case .dailyLimitReached(let date), .planned(let date, _): date
        default: nil
        }
    }

    public func startsAudit(at date: Date) -> Bool {
        if case .planned(let start, _) = self { start <= date } else { false }
    }
}
