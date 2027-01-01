import Foundation

/// Keeps one copy of each repository, and gives each fix its own branch and its own folder.
struct FixWorkshop: Sendable {
    let git: GitCommandLine
    let folders: FixFolders
    var remote: @Sendable (Repository.ID) -> String = GitHubRemote.url

    struct Start: Equatable {
        let commit: String
        let branch: String
        let recentTitles: [String]
    }

    private static let recentCommitCount = 10

    func prepare(_ finding: Finding, token: String) async throws -> Start {
        try await updateRepository(finding.repositoryID, token: token)
        let commit = try await inRepository(of: finding, ["rev-parse", "refs/remotes/origin/HEAD"]).firstLine
        await discard(finding)
        let branch = try await freeBranch(for: finding)
        let worktree = folders.worktree(of: finding)
        try createFolder(worktree.deletingLastPathComponent())
        try await inRepository(
            of: finding,
            ["worktree", "add", "--quiet", "--no-track", "-b", branch, path(worktree), commit]
        )
        return Start(commit: commit, branch: branch, recentTitles: try await recentTitles(of: finding, at: commit))
    }

    /// Goes back to work on a branch that has a pull request, with the commits that were added to it on GitHub.
    func resume(_ finding: Finding, token: String) async throws -> Start {
        guard let branch = finding.localFix?.branch else { throw AuditError.unexpected }
        try await inRepository(
            of: finding,
            ["fetch", "--quiet", remote(finding.repositoryID), "refs/heads/\(branch)"],
            token: token
        )
        let head = try await inRepository(of: finding, ["rev-parse", "FETCH_HEAD"]).firstLine
        try await inWorktree(of: finding, ["merge", "--quiet", "--ff-only", head])
        let commit = try await inWorktree(of: finding, ["rev-parse", "HEAD"]).firstLine
        return Start(commit: commit, branch: branch, recentTitles: try await recentTitles(of: finding, at: commit))
    }

    /// Back to the last commit, without the files that were added since.
    func restore(_ finding: Finding) async throws {
        try await inWorktree(of: finding, ["reset", "--quiet", "--hard", "HEAD"])
        try await inWorktree(of: finding, ["clean", "--quiet", "--force", "-d"])
    }

    func commit(_ finding: Finding, title: String, author: CommitAuthor, coAuthor: CoAuthor? = nil) async throws {
        try await inWorktree(of: finding, ["add", "--all"])
        guard try await !inWorktree(of: finding, ["diff", "--cached", "--name-only", "HEAD"]).isEmpty else { return }
        try await inWorktree(
            of: finding,
            [
                "-c", "user.name=\(author.displayName)", "-c", "user.email=\(author.email)",
                "commit", "--quiet", "--message=\(title)",
            ] + (coAuthor.map { ["--message=\($0.trailer)"] } ?? [])
        )
    }

    func push(_ finding: Finding, to branch: String, token: String) async throws {
        try await inWorktree(
            of: finding,
            ["push", "--quiet", remote(finding.repositoryID), "HEAD:refs/heads/\(branch)"],
            token: token
        )
    }

    func changes(of finding: Finding, since commit: String) async throws -> [FileDiff] {
        try await inWorktree(of: finding, ["add", "--all"])
        let diff = try await inWorktree(
            of: finding,
            ["diff", "--cached", "--no-color", "--no-ext-diff", "--no-textconv", "--find-renames", commit]
        )
        return FileDiff.read(diff)
    }

    /// A doubt counts as unsent work: it would be lost with the worktree.
    func holdsUnsentWork(_ finding: Finding, missingFrom pullRequest: PullRequest, token: String) async -> Bool {
        guard FileManager.default.fileExists(atPath: path(folders.worktree(of: finding))) else { return false }
        do {
            guard try await inWorktree(of: finding, ["status", "--porcelain"]).isEmpty else { return true }
            let commit = try await inWorktree(of: finding, ["rev-parse", "HEAD"]).firstLine
            if commit != pullRequest.headCommit {
                try await checkThat(commit, isIn: pullRequest, of: finding, token: token)
            }
            return false
        } catch {
            return true
        }
    }

    /// Commits can be added to a pull request from GitHub, and its branch is often deleted once it is merged.
    private func checkThat(
        _ commit: String,
        isIn pullRequest: PullRequest,
        of finding: Finding,
        token: String
    ) async throws {
        let repository = ["-C", path(folders.repository(finding.repositoryID))]
        let head = "refs/pull/\(pullRequest.number)/head"
        try await git.output(repository + ["fetch", "--quiet", remote(finding.repositoryID), head], token: token)
        try await git.output(repository + ["merge-base", "--is-ancestor", commit, pullRequest.headCommit])
    }

    func discard(_ finding: Finding) async {
        let worktree = folders.worktree(of: finding)
        _ = try? await inRepository(of: finding, ["worktree", "remove", "--force", path(worktree)])
        try? FileManager.default.removeItem(at: worktree)
        _ = try? await inRepository(of: finding, ["worktree", "prune"])
        for branch in await localBranches(of: finding) {
            _ = try? await inRepository(of: finding, ["branch", "--quiet", "-D", branch])
        }
    }

    private func localBranches(of finding: Finding) async -> [String] {
        let pattern = "refs/heads/\(finding.fixBranchPrefix)"
        let branches = try? await inRepository(
            of: finding,
            ["for-each-ref", "--format=%(refname:short)", pattern, "\(pattern)-*"]
        )
        return branches?.split(separator: "\n").map(String.init) ?? []
    }

    /// The branch of an earlier pull request can still be on GitHub, where another fix cannot replace it.
    private func freeBranch(for finding: Finding) async throws -> String {
        let taken = Set(
            try await inRepository(
                of: finding,
                ["for-each-ref", "--format=%(refname:lstrip=3)", "refs/remotes/origin"]
            ).split(separator: "\n").map(String.init)
        )
        var branch = finding.fixBranch
        var number = 2
        while taken.contains(branch) {
            branch = "\(finding.fixBranch)-\(number)"
            number += 1
        }
        return branch
    }

    private func recentTitles(of finding: Finding, at commit: String) async throws -> [String] {
        try await inRepository(
            of: finding,
            ["log", "--no-merges", "--format=%s", "--max-count=\(Self.recentCommitCount)", commit]
        ).split(separator: "\n").map(String.init)
    }

    private func updateRepository(_ id: Repository.ID, token: String) async throws {
        let repository = folders.repository(id)
        if FileManager.default.fileExists(atPath: path(repository)) {
            try await git.output(["-C", path(repository), "fetch", "--quiet", "--prune", "origin"], token: token)
            try await git.output(["-C", path(repository), "remote", "set-head", "origin", "--auto"], token: token)
        } else {
            try await clone(id, into: repository, token: token)
        }
    }

    /// The copy gets its name once it is complete, so that an interrupted download is never taken for a repository.
    private func clone(_ id: Repository.ID, into repository: URL, token: String) async throws {
        let partial = repository.appendingPathExtension("partial")
        try? FileManager.default.removeItem(at: partial)
        try createFolder(repository.deletingLastPathComponent())
        try await git.output(["clone", "--quiet", "--no-checkout", remote(id), path(partial)], token: token)
        try FileManager.default.moveItem(at: partial, to: repository)
    }

    private func createFolder(_ folder: URL) throws {
        try FileManager.default.createDirectory(
            at: folder,
            withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700]
        )
    }

    @discardableResult
    private func inRepository(of finding: Finding, _ arguments: [String], token: String? = nil) async throws -> String {
        try await git.output(["-C", path(folders.repository(finding.repositoryID))] + arguments, token: token)
    }

    /// The agent can write in the worktree, so the link to the repository that git keeps there is not trusted: another
    /// one could bring settings that start a program.
    @discardableResult
    private func inWorktree(of finding: Finding, _ arguments: [String], token: String? = nil) async throws -> String {
        let gitFolder = folders.repository(finding.repositoryID).appending(path: ".git/worktrees/\(finding.id)")
        let worktree = path(folders.worktree(of: finding))
        return try await git.output(
            ["-C", worktree, "--git-dir", path(gitFolder), "--work-tree", worktree] + arguments,
            token: token
        )
    }

    private func path(_ url: URL) -> String {
        url.path(percentEncoded: false)
    }
}
