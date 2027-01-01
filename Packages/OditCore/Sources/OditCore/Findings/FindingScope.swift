/// The part of a list that the person asks to see.
public enum FindingScope: String, Identifiable, Sendable {
    case open
    case closed
    case fixed
    case rejected
    case all

    public var id: Self { self }

    public func contains(_ status: FindingStatus) -> Bool {
        switch self {
        case .open: !status.isClosed
        case .closed: status.isClosed
        case .fixed: status == .fixed
        case .rejected: status == .rejected
        case .all: true
        }
    }
}
