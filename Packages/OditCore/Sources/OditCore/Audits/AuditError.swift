import Foundation

public enum AuditError: Error, Codable, Equatable, Sendable {
    case gitHub(GitHubError)
    case gitFailed(details: String)
    case agentNotFound
    case agentNotSupported
    case agentFailed(details: String)
    case usageLimitReached(until: Date?)
    case unreadableReport
    case timeLimitReached(TimeLimit)
    case nothingChanged(details: String)
    case pullRequestFailed(details: String)
    case pushFailed(details: String)
    case foreignRepository(path: String, isFixKept: Bool)
    case notSaved
    case unexpected

    public init(_ error: any Error) {
        switch error {
        case let error as AuditError: self = error
        case let error as GitHubError: self = .gitHub(error)
        default: self = .unexpected
        }
    }
}
