public enum GitHubSignIn: Equatable, Sendable {
    case signedOut
    case connecting
    case showingCode(DeviceCode)
    case waitingForApproval(DeviceCode)
    case signedIn(login: String, method: GitHubSignInMethod)

    public var isSignedIn: Bool {
        if case .signedIn = self { true } else { false }
    }
}
