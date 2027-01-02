public struct RepositoryChoices: Codable, Equatable, Sendable {
    public var organizations: [Organization]
    public var repositories: [Repository]
    private var queue: [Repository.ID]?
    private var hidden: [Repository]?

    public var queuedRepositoryIDs: [Repository.ID] {
        queue ?? []
    }

    public var hiddenRepositories: [Repository] {
        hidden ?? []
    }

    public init(
        organizations: [Organization] = [],
        repositories: [Repository] = [],
        queuedRepositoryIDs: [Repository.ID] = [],
        hiddenRepositories: [Repository] = []
    ) {
        self.organizations = organizations
        self.repositories = repositories
        self.queue = queuedRepositoryIDs
        self.hidden = hiddenRepositories
    }
}
