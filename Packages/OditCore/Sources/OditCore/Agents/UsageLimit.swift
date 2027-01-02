/// An agent says in plain text that the plan of the person is used up.
enum UsageLimit {
    /// Only the limits of a plan: the limit of a context or of a duration says something about the audit itself.
    static func isReached(in message: String) -> Bool {
        message.contains(/hit your [^.]{0,40}limit|reached your ([a-z0-9-]+ )?usage limit/.ignoresCase())
            || message.contains(/(usage|spend|session|daily|weekly|monthly|[0-9]+-hour) limit reached/.ignoresCase())
            || message.contains(/quota (reached|exceeded)|exhausted your (quota|capacity)|RESOURCE_EXHAUSTED/.ignoresCase())
            || message.contains(/hit your spend cap|out of credits/.ignoresCase())
    }
}

extension AuditError {
    static func agentFailure(_ details: String) -> AuditError {
        UsageLimit.isReached(in: details) ? .usageLimitReached(until: nil) : .agentFailed(details: details)
    }
}
