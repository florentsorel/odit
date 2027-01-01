public enum GitHubCredential: Codable, Equatable, Sendable {
    case browser(OAuthTokens)
    case commandLine
    case token(String)

    public var method: GitHubSignInMethod {
        switch self {
        case .browser: .browser
        case .commandLine: .commandLine
        case .token: .token
        }
    }
}
