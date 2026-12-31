public enum AuditStatus: Equatable, Sendable {
    case disconnected
    case auditing
    case paused
    case onlyOnRequest
    case scheduled

    /// An audit in progress wins over the pause: pausing stops the next audits, not the current one.
    public static func resolve(
        isSignedIn: Bool,
        isAuditing: Bool,
        isPaused: Bool,
        frequency: AuditFrequency
    ) -> AuditStatus {
        if !isSignedIn {
            .disconnected
        } else if isAuditing {
            .auditing
        } else if isPaused {
            .paused
        } else if frequency == .onlyOnRequest {
            .onlyOnRequest
        } else {
            .scheduled
        }
    }
}
