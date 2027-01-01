public protocol GitHubAccountStore: Sendable {
    func load() throws -> GitHubAccount?
    func save(_ account: GitHubAccount) throws
    func delete() throws
}
