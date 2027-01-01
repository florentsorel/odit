public enum FindingAction: CaseIterable, Sendable {
    case fixLocally
    case handToRemoteAgent
    case createTicket
    case reject
    case markAsFixed
    case reopen
    case discardFix
    case createPullRequest

    /// These actions have to start something outside the app. Until they do, offering them would announce work that
    /// nobody does.
    public var isSupported: Bool {
        switch self {
        case .handToRemoteAgent, .createTicket: false
        case .fixLocally, .reject, .markAsFixed, .reopen, .discardFix, .createPullRequest: true
        }
    }

    public var resultingStatus: FindingStatus {
        switch self {
        case .fixLocally: .fixingLocally
        case .handToRemoteAgent: .handedToRemoteAgent
        case .createTicket: .ticketCreated
        case .reject: .rejected
        case .createPullRequest: .pullRequestCreated
        case .markAsFixed: .fixed
        case .reopen, .discardFix: .toTriage
        }
    }
}
