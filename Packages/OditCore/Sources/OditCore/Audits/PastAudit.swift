import Foundation

public enum PastAudit: Identifiable, Equatable, Sendable {
    case finished(AuditRecord)
    case failed(FailedAudit)

    public var id: UUID {
        switch self {
        case .finished(let audit): audit.id
        case .failed(let audit): audit.id
        }
    }

    var date: Date {
        switch self {
        case .finished(let audit): audit.date
        case .failed(let audit): audit.date
        }
    }
}
