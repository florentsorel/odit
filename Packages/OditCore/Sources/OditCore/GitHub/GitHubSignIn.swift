public enum GitHubSignIn: Equatable, Sendable {
    case signedOut
    case connecting
    case showingCode(DeviceCode)
    case waitingForApproval(DeviceCode)
    case signedIn(login: String, method: GitHubSignInMethod)

    public var isSignedIn: Bool {
        login != nil
    }

    public var login: String? {
        if case .signedIn(let login, _) = self { login } else { nil }
    }
}
