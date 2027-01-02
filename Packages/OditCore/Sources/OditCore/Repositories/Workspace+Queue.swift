import Foundation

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

    public var hasNextRepository: Bool {
        !queuedRepositories.isEmpty || !automaticRepositories.isEmpty
    }

    /// The queue goes first, in the order it was filled. Once it is empty, an automatic repository is drawn at random,
    /// and a priority one counts several times in the draw. The last one is taken again only if there is no other, and
    /// one that keeps failing is left out of the draw for a while.
    public func nextRepository(
        after lastID: Repository.ID? = nil,
        at date: Date,
        using generator: inout some RandomNumberGenerator
    ) -> Repository? {
        let drawn = drawnRepositories(at: date)
        return queuedRepositories.first { $0.id != lastID }
            ?? draw(among: drawn.filter { $0.id != lastID }, using: &generator)
            ?? queuedRepositories.first
            ?? drawn.first
    }

    var automaticRepositories: [Repository] {
        auditedRepositories.filter { $0.mode == .automatic }
    }

    private func draw(
        among repositories: [Repository],
        using generator: inout some RandomNumberGenerator
    ) -> Repository? {
        repositories
            .flatMap { Array(repeating: $0, count: $0.isPriority ? Self.priorityWeight : 1) }
            .randomElement(using: &generator)
    }
}
