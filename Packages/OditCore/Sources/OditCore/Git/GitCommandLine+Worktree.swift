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
                guard try await isWhereGitWorks(submodule) else { return "\(submodule.files)/.git" }
                if let link = try await foreignRepository(in: submodule) { return link }
            case nil: continue
            }
        }
        return nil
    }

    /// The settings of a submodule name the folder of its files. With the link of another submodule, git would go to
    /// a folder that is not the one checked here.
    /// The name of a folder can hold a line break: only the last one of the answer comes from git.
    private func isWhereGitWorks(_ submodule: GitWorktree) async throws -> Bool {
        do {
            let answer = try await output(["-C", submodule.files, "rev-parse", "--show-toplevel"])
            return GitWorktree.isSameFolder(String(Substring(answer.utf8.dropLast())), submodule.files)
        } catch AuditError.gitFailed {
            return false
        }
    }

    /// The submodules of the index, and the repositories that are not in it: git lists each of those as one folder.
    /// Bytes and not characters, because some characters join the slash or the tab next to them.
    private static func nestedFolders(in list: String) -> [String] {
        list.utf8.split(separator: 0).compactMap { entry in
            if entry.last == UInt8(ascii: "/") { return String(Substring(entry.dropLast())) }
            guard entry.starts(with: submoduleMode.utf8), let tab = entry.firstIndex(of: UInt8(ascii: "\t")) else {
                return nil
            }
            return String(Substring(entry[entry.index(after: tab)...]))
        }
    }
}
