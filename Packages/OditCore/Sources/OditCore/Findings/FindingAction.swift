public enum FindingAction: CaseIterable, Sendable {
    case fixLocally
    case handToRemoteAgent
    case createTicket
    case reject
    case markAsFixed
    case moveBackToTriage

    public var resultingStatus: FindingStatus {
        switch self {
        case .fixLocally: .fixingLocally
        case .handToRemoteAgent: .handedToRemoteAgent
        case .createTicket: .ticketCreated
        case .reject: .rejected
        case .markAsFixed: .fixed
        case .moveBackToTriage: .toTriage
        }
    }
}
