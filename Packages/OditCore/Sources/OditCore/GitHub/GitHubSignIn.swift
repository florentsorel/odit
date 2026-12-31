public enum GitHubSignIn: Equatable, Sendable {
    case signedOut
    case showingCode
    case waitingForApproval
    case signedIn(GitHubSignInMethod)

    public var isSignedIn: Bool {
        if case .signedIn = self { true } else { false }
    }
}
