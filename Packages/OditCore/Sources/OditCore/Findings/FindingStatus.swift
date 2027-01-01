public enum FindingStatus: String, CaseIterable, Codable, Sendable {
    case toTriage
    case fixingLocally
    case fixReady
    case pullRequestCreated
    case handedToRemoteAgent
    case ticketCreated
    case fixed
    case rejected

    public var isClosed: Bool {
        self == .fixed || self == .rejected
    }

    public var availableActions: [FindingAction] {
        switch self {
        case .toTriage: [.fixLocally, .handToRemoteAgent, .createTicket, .markAsFixed, .reject]
        case .fixingLocally: []
        case .fixReady: [.createPullRequest, .markAsFixed, .discardFix]
        case .pullRequestCreated: [.markAsFixed, .discardFix]
        case .handedToRemoteAgent, .ticketCreated: [.markAsFixed, .reopen]
        case .fixed, .rejected: [.reopen]
        }
    }
}
