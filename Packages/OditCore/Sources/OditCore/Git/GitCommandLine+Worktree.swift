extension GitCommandLine {
    private static let submoduleMode = "160000 "

    /// The agent and the person can write in a worktree. Git goes into the repositories it finds there and starts the
    /// programs named in their settings (`core.fsmonitor`, filters), which no option turns off: nothing runs while there
    /// is one that git did not put there itself.
    func output(_ arguments: [String], in worktree: GitWorktree, token: String? = nil) async throws -> String {
        if let link = try await foreignRepository(in: worktree) {
            throw AuditError.foreignRepository(
                path: String(link.dropFirst(worktree.files.count + 1)),
                isFixKept: true
            )
        }
        return try await output(worktree.options + arguments, token: token)
    }

    /// A submodule can have its own submodules, and git goes into them too.
    private func foreignRepository(in worktree: GitWorktree) async throws -> String? {
        if let link = worktree.replacedLink { return link }
        let list = try await output(
            worktree.options + ["ls-files", "-z", "--stage", "--others", "--exclude-standard"]
        )
        for path in Self.nestedFolders(in: list) {
            switch worktree.nestedRepository(at: path) {
            case .foreign(let link): return link
            case .submodule(let submodule):
                if let link = try await foreignRepository(in: submodule) { return link }
            case nil: continue
            }
        }
        return nil
    }

    /// The submodules of the index, and the repositories that are not in it: git lists each of those as one folder.
    private static func nestedFolders(in list: String) -> [String] {
        list.split(separator: "\0").compactMap { entry in
            if entry.hasSuffix("/") { return String(entry.dropLast()) }
            guard entry.hasPrefix(submoduleMode), let tab = entry.firstIndex(of: "\t") else { return nil }
            return String(entry[entry.index(after: tab)...])
        }
    }
}
