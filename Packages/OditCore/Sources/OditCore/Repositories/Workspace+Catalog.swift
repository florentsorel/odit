extension Workspace {
    public var choices: RepositoryChoices {
        RepositoryChoices(
            organizations: organizations,
            repositories: repositories,
            queuedRepositoryIDs: queuedRepositoryIDs,
            hiddenRepositories: hiddenRepositories
        )
    }

    /// What appears on GitHub is never chosen by itself: an audit spends the plan of the person's agent. What GitHub
    /// stops showing can come back, when an organization gives the access again for example.
    public mutating func update(from catalog: GitHubCatalog) {
        let known = repositories + hiddenRepositories
        let knownRepositories = Dictionary(known.map { ($0.id, $0) }) { first, _ in first }
        organizations = catalog.organizationIDs.map(Organization.init)
        repositories = catalog.repositories.map { entry in
            let repository = Repository(organizationID: entry.organizationID, name: entry.name, isIncluded: false)
            return (knownRepositories[repository.id] ?? repository).updated(from: entry)
        }
        let shownIDs = Set(repositories.map(\.id))
        hiddenRepositories = known.filter { $0.hasChoices && !shownIDs.contains($0.id) }
    }
}
