import Foundation

/// Odit only reads with its own access to GitHub. What it writes goes through the GitHub CLI and its account.
struct PullRequestCommandLine: Sendable {
    private static let environment = ["GH_HOST": "github.com", "GH_PROMPT_DISABLED": "1", "GH_NO_UPDATE_NOTIFIER": "1"]

    let finder: ExecutableFinder
    let runner: any CommandRunner

    func token() async throws -> String {
        try await InstalledGitHubCommandLine(finder: finder, runner: runner).token()
    }

    func author(in repositoryID: Repository.ID) async throws -> CommitAuthor {
        let result = try await run(["api", "user"])
        guard result.hasSucceeded else { throw failure(result) }
        let account = try JSONDecoder().decode(CommitAccount.self, from: Data(result.output.utf8))
        return CommitAuthor(account: account, knownEmail: try await lastEmail(of: account, in: repositoryID))
    }

    private func lastEmail(of account: CommitAccount, in repositoryID: Repository.ID) async throws -> String? {
        let result = try await run(["api", "repos/\(repositoryID)/commits?author=\(account.login)&per_page=1"])
        let commits = try? JSONDecoder().decode([PastCommit].self, from: Data(result.output.utf8))
        return commits?.first?.commit.author.email
    }

    func create(_ draft: PullRequestDraft, from branch: String, in repositoryID: Repository.ID) async throws -> URL {
        let result = try await run(
            ["pr", "create", "--repo", repositoryID, "--head", branch, "--title=\(draft.commitTitle)", "--body-file", "-"],
            input: draft.body
        )
        guard let url = Self.url(in: result) else { throw failure(result) }
        return url
    }

    /// The pull request can exist already, when the app quit before it could note the address.
    private static func url(in result: CommandResult) -> URL? {
        let text = result.hasSucceeded ? result.output : result.errors
        guard result.hasSucceeded || text.contains("already exists") else { return nil }
        return text.firstMatch(of: /https:\/\/github\.com\/[^\s\/]+\/[^\s\/]+\/pull\/\d+/).flatMap { URL(string: String($0.0)) }
    }

    private func run(_ arguments: [String], input: String = "") async throws -> CommandResult {
        guard let path = finder.path(of: InstalledGitHubCommandLine.command) else {
            throw GitHubError.commandLineNotFound
        }
        return try await runner.run(Command(
            path: path,
            arguments: arguments,
            environment: Self.environment,
            input: input,
            usesGitHubAccount: true
        ))
    }

    private func failure(_ result: CommandResult) -> AuditError {
        .pullRequestFailed(details: result.errors.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}
