public enum FindingStatus: String, CaseIterable, Codable, Sendable {
    case toTriage
    case fixingLocally
    case handedToRemoteAgent
    case ticketCreated
    case fixed
    case rejected

    public var availableActions: [FindingAction] {
        switch self {
        case .toTriage: [.fixLocally, .handToRemoteAgent, .createTicket, .markAsFixed, .reject]
        case .fixingLocally, .handedToRemoteAgent, .ticketCreated: [.markAsFixed, .moveBackToTriage]
        case .fixed, .rejected: [.moveBackToTriage]
        }
    }
}
