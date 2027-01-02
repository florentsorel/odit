import Foundation
import OditCore

extension AuditSetback {
    func message(lastFailure: FailedAudit?) -> LocalizedStringResource {
        switch self {
        case .usageLimit: AuditError.usageLimitReached(until: nil).message
        case .failure: Self.failure(lastFailure)
        case .repeatedFailures:
            "Several audits failed in a row, so Odit waits longer. \(String(localized: Self.failure(lastFailure)))"
        }
    }

    private static func failure(_ audit: FailedAudit?) -> LocalizedStringResource {
        guard let audit else { return "The last audit failed." }
        return "The audit of \(Repository.name(of: audit.repositoryID)) failed. \(String(localized: audit.error.message))"
    }
}
