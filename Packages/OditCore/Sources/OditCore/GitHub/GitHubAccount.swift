public struct GitHubAccount: Codable, Equatable, Sendable {
    public let login: String
    public internal(set) var credential: GitHubCredential

    public init(login: String, credential: GitHubCredential) {
        self.login = login
        self.credential = credential
    }
}
