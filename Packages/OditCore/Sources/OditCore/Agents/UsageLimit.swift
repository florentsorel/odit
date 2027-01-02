import Foundation

/// An agent says in plain text that the plan of the person is used up.
enum UsageLimit {
    static func isReached(in message: String) -> Bool {
        let limit = /hit your .*limit|(usage|spend) limit reached|quota (reached|exceeded)|exhausted your (quota|capacity)|RESOURCE_EXHAUSTED/
        return message.contains(limit.ignoresCase())
    }
}

extension AuditError {
    static func agentFailure(_ details: String) -> AuditError {
        UsageLimit.isReached(in: details) ? .usageLimitReached(until: nil) : .agentFailed(details: details)
    }
}
