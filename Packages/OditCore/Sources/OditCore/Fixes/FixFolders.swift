import Foundation

public struct FixFolders: Equatable, Sendable {
    private let root: URL

    public init(root: URL) {
        self.root = root
    }

    /// Where the fix of a finding can be opened and edited.
    public func worktree(of finding: Finding) -> URL {
        root.appending(path: "worktrees/\(finding.repositoryID)/\(finding.id)")
    }

    func repository(_ id: Repository.ID) -> URL {
        root.appending(path: "repos/\(id)")
    }

    func temporary(of finding: Finding) -> URL {
        root.appending(path: "temporary/\(finding.id)")
    }
}
