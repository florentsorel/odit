public enum FindingAction: CaseIterable, Sendable {
    case fixLocally
    case handToRemoteAgent
    case createTicket
    case reject
    case markAsFixed
    case moveBackToTriage

    /// These actions have to start something outside the app. Until they do, offering them would announce work that
    /// nobody does.
    public var isSupported: Bool {
        switch self {
        case .fixLocally, .handToRemoteAgent, .createTicket: false
        case .reject, .markAsFixed, .moveBackToTriage: true
        }
    }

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
