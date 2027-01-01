public enum GitHubOAuthApp {
    public static let clientID = "Ov23lijprAbNfH2G2TPB"
    public static let scopes = ["repo", "read:org"]

    /// The page where the person grants an organization to the app, or asks its owners to.
    public static let accessPage = "https://github.com/settings/connections/applications/\(clientID)"
}
