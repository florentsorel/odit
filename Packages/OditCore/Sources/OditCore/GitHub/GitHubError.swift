import Foundation

public enum GitHubError: Error, Codable, Equatable, Sendable {
    case offline
    case approvalDenied
    case codeExpired
    case signInExpired
    case unauthorized
    case rateLimited(until: Date?)
    case commandLineNotFound
    case commandLineSignedOut
    case keychain(status: Int32)
    case unexpected

    public init(_ error: any Error) {
        switch error {
        case let error as GitHubError: self = error
        case let error as URLError where error.code != .badServerResponse: self = .offline
        default: self = .unexpected
        }
    }

    /// Only GitHub can end a sign-in. `gh` can fail for a moment, when the keychain is locked for example.
    public var endsSignIn: Bool {
        switch self {
        case .signInExpired, .unauthorized: true
        default: false
        }
    }
}
