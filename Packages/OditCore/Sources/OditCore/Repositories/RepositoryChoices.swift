public struct RepositoryChoices: Codable, Equatable, Sendable {
    public var organizations: [Organization]
    public var repositories: [Repository]

    public init(organizations: [Organization] = [], repositories: [Repository] = []) {
        self.organizations = organizations
        self.repositories = repositories
    }
}
