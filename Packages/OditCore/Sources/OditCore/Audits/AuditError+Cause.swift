extension AuditError {
    /// Another repository would have failed the same way: nothing is held against this one.
    var isFromOutside: Bool {
        switch self {
        case .gitHub, .usageLimitReached, .agentNotFound, .agentNotSupported, .notSaved: true
        case .gitFailed(let details), .agentFailed(let details): Self.saysConnectionIsLost(details)
        default: false
        }
    }

    /// The words of git, Claude Code and Antigravity. An answer that is only slow is left out: a repository that is too
    /// large can be the reason.
    private static func saysConnectionIsLost(_ details: String) -> Bool {
        details.contains(/connection (lost|closed|dropped|refused|reset|timed out|error)|went to sleep/.ignoresCase())
            || details.contains(/unable to connect to API|can.t reach the API|no internet route|socket is closed/.ignoresCase())
            || details.contains(/could not resolve host|failed to connect to|no such host|network is unreachable/.ignoresCase())
    }
}
