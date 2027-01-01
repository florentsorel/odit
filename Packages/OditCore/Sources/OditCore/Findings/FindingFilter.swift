/// The pages of the sidebar.
public enum FindingFilter: String, CaseIterable, Identifiable, Sendable {
    case toTriage
    case inProgress
    case closed

    public var id: Self { self }

    public func contains(_ status: FindingStatus) -> Bool {
        switch status {
        case .toTriage: self == .toTriage
        case .fixingLocally, .fixReady, .pullRequestCreated, .handedToRemoteAgent, .ticketCreated: self == .inProgress
        case .fixed, .rejected: self == .closed
        }
    }
}
