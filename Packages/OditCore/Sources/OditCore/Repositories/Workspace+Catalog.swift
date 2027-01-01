extension Workspace {
    public var choices: RepositoryChoices {
        RepositoryChoices(
            organizations: organizations,
            repositories: repositories,
            queuedRepositoryIDs: queuedRepositoryIDs
        )
    }

    /// What appears on GitHub is never chosen by itself: an audit spends the plan of the person's agent.
    public mutating func update(from catalog: GitHubCatalog) {
        let knownRepositories = Dictionary(repositories.map { ($0.id, $0) }) { first, _ in first }
        organizations = catalog.organizationIDs.map(Organization.init)
        repositories = catalog.repositories.map { entry in
            let repository = Repository(organizationID: entry.organizationID, name: entry.name, isIncluded: false)
            return (knownRepositories[repository.id] ?? repository).updated(from: entry)
        }
    }
}
