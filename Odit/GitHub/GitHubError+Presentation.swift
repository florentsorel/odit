import Foundation
import OditCore

extension GitHubError {
    var message: LocalizedStringResource {
        switch self {
        case .offline: "GitHub cannot be reached. Check your connection and try again."
        case .approvalDenied: "The request was refused on GitHub."
        case .codeExpired: "The code has expired. Start again to get a new one."
        case .signInExpired: "Your sign-in has expired. Sign in again."
        case .unauthorized: "GitHub does not accept this sign-in. Sign in again."
        case .rateLimited: "GitHub has received too many requests from your account. Try again in an hour."
        case .commandLineNotFound: "The GitHub CLI was not found on this Mac."
        case .commandLineSignedOut: "The GitHub CLI is not signed in. Run gh auth login in Terminal, then try again."
        case .keychain(let status): "The Keychain refused access (error \(status))."
        case .unexpected: "GitHub gave an unexpected answer. Try again."
        }
    }
}
