extension Workspace {
    private static let priorityWeight = 3

    /// The queue is not cleaned when the choices change, so a queued repository counts only while it is audited.
    public var queuedRepositories: [Repository] {
        let audited = Dictionary(auditedRepositories.map { ($0.id, $0) }) { first, _ in first }
        return queuedRepositoryIDs.compactMap { audited[$0] }
    }

    public func queuePosition(of repositoryID: Repository.ID) -> Int? {
        queuedRepositories.firstIndex { $0.id == repositoryID }.map { $0 + 1 }
    }

    public func isQueued(_ repositoryID: Repository.ID) -> Bool {
        queuePosition(of: repositoryID) != nil
    }

    public mutating func toggleQueue(for repositoryID: Repository.ID) {
        let wasQueued = isQueued(repositoryID)
        queuedRepositoryIDs.removeAll { $0 == repositoryID }
        if !wasQueued, auditedRepositories.contains(where: { $0.id == repositoryID }) {
            queuedRepositoryIDs.append(repositoryID)
        }
    }

    public mutating func reorderQueue(_ repositoryIDs: [Repository.ID]) {
        queuedRepositoryIDs = repositoryIDs
    }

    /// The queue goes first, in the order it was filled. Once it is empty, an automatic repository is drawn at random,
    /// and a priority one counts several times in the draw.
    public func nextRepository(using generator: inout some RandomNumberGenerator) -> Repository? {
        queuedRepositories.first ?? auditedRepositories
            .filter { $0.mode == .automatic }
            .flatMap { Array(repeating: $0, count: $0.isPriority ? Self.priorityWeight : 1) }
            .randomElement(using: &generator)
    }
}
