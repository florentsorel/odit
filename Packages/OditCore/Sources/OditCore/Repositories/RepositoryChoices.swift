public struct RepositoryChoices: Codable, Equatable, Sendable {
    public var organizations: [Organization]
    public var repositories: [Repository]
    private var queue: Set<Repository.ID>?

    public var queuedRepositoryIDs: Set<Repository.ID> {
        queue ?? []
    }

    public init(
        organizations: [Organization] = [],
        repositories: [Repository] = [],
        queuedRepositoryIDs: Set<Repository.ID> = []
    ) {
        self.organizations = organizations
        self.repositories = repositories
        self.queue = queuedRepositoryIDs
    }
}
