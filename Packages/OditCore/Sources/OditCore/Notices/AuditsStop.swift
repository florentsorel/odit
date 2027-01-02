/// Why the automatic audits need the person.
public enum AuditsStop: Equatable, Sendable {
    case disconnected
    case repeatedFailures(last: FailedAudit)

    public static let disconnectedNoticeID = "audits:disconnected"
    public static let failuresNoticeID = "audits:failures"

    var noticeID: String {
        switch self {
        case .disconnected: Self.disconnectedNoticeID
        case .repeatedFailures: Self.failuresNoticeID
        }
    }
}
