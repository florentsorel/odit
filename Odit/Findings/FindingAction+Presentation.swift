import OditCore
import SwiftUI

extension FindingAction {
    static let menuGroups: [[FindingAction]] = [
        [.fixLocally, .handToRemoteAgent, .createTicket, .reject],
        [.createPullRequest, .markAsFixed, .reopen, .discardFix],
    ]

    func title(agentName: String) -> LocalizedStringResource {
        switch self {
        case .fixLocally: "Fix with \(agentName)"
        case .handToRemoteAgent: "Hand to a Remote Agent"
        case .createTicket: "Create Ticket"
        case .reject: "Reject…"
        case .markAsFixed: "Mark as Fixed"
        case .reopen: "Reopen"
        case .discardFix: "Discard Fix…"
        case .createPullRequest: "Create Pull Request…"
        }
    }

    var symbolName: String {
        switch self {
        case .fixLocally: "hammer"
        case .handToRemoteAgent: "paperplane"
        case .createTicket: "ticket"
        case .reject: "xmark.circle"
        case .markAsFixed: "checkmark.circle"
        case .reopen: "tray"
        case .discardFix: "arrow.uturn.backward"
        case .createPullRequest: "arrow.triangle.pull"
        }
    }

    var role: ButtonRole? {
        self == .reject || self == .discardFix ? .destructive : nil
    }
}
