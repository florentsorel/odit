import Foundation
import OditCore

extension FindingStatus {
    var title: LocalizedStringResource {
        switch self {
        case .toTriage: "To triage"
        case .fixingLocally: "Being fixed on this Mac"
        case .fixReady: "Fix to review"
        case .pullRequestCreated: "Pull request created"
        case .handedToRemoteAgent: "Handed to a Remote Agent"
        case .ticketCreated: "Ticket created"
        case .fixed: "Fixed"
        case .rejected: "Rejected"
        }
    }
}
