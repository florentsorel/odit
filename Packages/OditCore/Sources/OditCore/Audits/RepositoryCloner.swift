import Foundation

struct RepositoryCloner: Sendable {
    /// The command line tools of Apple put git here, outside of the folders where people install their own.
    private static let systemGit = "/usr/bin/git"

    let finder: ExecutableFinder
    let runner: any CommandRunner

    func clone(_ repositoryID: Repository.ID, token: String, into folder: URL) async throws -> String {
        let git = finder.path(of: "git") ?? Self.systemGit
        let clone = try await runner.run(Command(
            path: git,
            arguments: [
                "clone", "--quiet", "--depth", "1", "--single-branch", "--no-tags",
                "https://github.com/\(repositoryID).git", folder.path(percentEncoded: false),
            ],
            environment: Self.environment(token: token)
        ))
        guard clone.hasSucceeded else { throw AuditError.cloneFailed(details: clone.errors.firstLine) }
        let commit = try await runner.output(
            of: git,
            arguments: ["-C", folder.path(percentEncoded: false), "rev-parse", "HEAD"]
        )
        guard let commit = commit?.firstLine, !commit.isEmpty else { throw AuditError.cloneFailed(details: "") }
        return commit
    }

    func files(in clone: URL) async throws -> [String] {
        let output = try await runner.output(
            of: finder.path(of: "git") ?? Self.systemGit,
            arguments: ["-C", clone.path(percentEncoded: false), "ls-files"]
        )
        return output?.split(separator: "\n").map(String.init) ?? []
    }

    /// The token goes through the environment: an argument is visible to every program of the Mac, and a URL is kept in
    /// the clone. The settings of the person are left out, because they can start hooks and filters.
    private static func environment(token: String) -> [String: String] {
        let credentials = Data("x-access-token:\(token)".utf8).base64EncodedString()
        let settings = [
            ("http.https://github.com/.extraHeader", "Authorization: Basic \(credentials)"),
            ("core.hooksPath", "/dev/null"),
            ("core.symlinks", "false"),
        ]
        var environment = [
            "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_CONFIG_GLOBAL": "/dev/null",
            "GIT_TERMINAL_PROMPT": "0",
            "GIT_CONFIG_COUNT": "\(settings.count)",
        ]
        for (index, setting) in settings.enumerated() {
            environment["GIT_CONFIG_KEY_\(index)"] = setting.0
            environment["GIT_CONFIG_VALUE_\(index)"] = setting.1
        }
        return environment
    }
}
