extension AuditError {
    /// Any repository would have failed the same way, at once, or it is about a fix and not about an audit.
    var canComeFromRepository: Bool {
        switch self {
        case .gitHub, .usageLimitReached, .agentNotFound, .agentNotSupported, .foreignRepository, .notSaved: false
        default: true
        }
    }

    public var isForeignRepository: Bool {
        if case .foreignRepository = self { true } else { false }
    }

    /// Most often the connection of the Mac, but a repository can also lose it every time.
    var isLostConnection: Bool {
        switch self {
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
