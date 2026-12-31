import Foundation
import OditCore

extension GitHubSignInMethod {
    var title: LocalizedStringResource {
        switch self {
        case .browser: "Approved in your browser"
        case .commandLine: "Using the GitHub CLI account"
        case .token: "Using a token"
        }
    }
}
