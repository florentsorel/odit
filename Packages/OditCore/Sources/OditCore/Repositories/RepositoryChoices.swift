public struct RepositoryChoices: Codable, Equatable, Sendable {
    public var organizations: [Organization]
    public var repositories: [Repository]
    private var queue: [Repository.ID]?

    public var queuedRepositoryIDs: [Repository.ID] {
        queue ?? []
    }

    public init(
        organizations: [Organization] = [],
        repositories: [Repository] = [],
        queuedRepositoryIDs: [Repository.ID] = []
    ) {
        self.organizations = organizations
        self.repositories = repositories
        self.queue = queuedRepositoryIDs
    }
}
