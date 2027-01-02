import Foundation
import OditCore

extension AuditError {
    var message: LocalizedStringResource {
        switch self {
        case .gitHub(let error): error.message
        case .gitFailed: "Git could not get the repository ready."
        case .agentNotFound: "The agent was not found on this Mac."
        case .agentNotSupported: "This agent cannot audit yet."
        case .agentFailed: "The agent stopped before the end."
        case .usageLimitReached: "The usage limit of the agent is reached."
        case .nothingChanged: "The agent changed nothing."
        case .unreadableReport: "The agent finished without a report Odit can read."
        case .timeLimitReached(.audit):
            "The audit was stopped: it was not finished after \(TimeLimit.audit.minutes) minutes."
        case .timeLimitReached(.fix):
            "The fix was stopped: it was not finished after \(TimeLimit.fix.minutes) minutes."
        case .pullRequestFailed: "The pull request could not be created."
        case .pushFailed: "The changes could not be pushed."
        case .foreignRepository: "This fix contains another Git repository."
        case .notSaved: "The findings could not be saved on this Mac."
        case .unexpected: "Something unexpected went wrong. Try again."
        }
    }

    var details: String? {
        switch self {
        case .gitFailed(let details), .agentFailed(let details), .nothingChanged(let details),
            .pullRequestFailed(let details), .pushFailed(let details):
            details.isEmpty ? nil : details
        case .foreignRepository(let path, isFixKept: true):
            String(localized: "Odit ran nothing from “\(path)”. Move it out of the folder of the fix, or discard the fix.")
        case .foreignRepository(let path, isFixKept: false):
            String(localized: "Odit ran nothing from “\(path)”, and deleted the fix.")
        default: nil
        }
    }
}
