import Foundation
import OditCore

extension AuditError {
    var message: LocalizedStringResource {
        switch self {
        case .gitHub(let error): error.message
        case .cloneFailed: "The repository could not be downloaded from GitHub."
        case .agentNotFound: "The agent was not found on this Mac."
        case .agentNotSupported: "Odit can audit with Claude Code only for now."
        case .agentFailed: "The agent stopped before the end of the audit."
        case .unreadableReport: "The agent finished without a report Odit can read."
        case .notSaved: "The findings could not be saved on this Mac."
        case .unexpected: "The audit failed for an unknown reason. Try again."
        }
    }

    var details: String? {
        switch self {
        case .cloneFailed(let details), .agentFailed(let details): details.isEmpty ? nil : details
        default: nil
        }
    }
}
