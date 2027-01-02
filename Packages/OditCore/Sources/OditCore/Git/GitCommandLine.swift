import Foundation

struct GitCommandLine: Sendable {
    /// The command line tools of Apple put git here, outside of the folders where people install their own.
    private static let systemGit = "/usr/bin/git"

    let finder: ExecutableFinder
    let runner: any CommandRunner
    /// A link in a repository can lead to a file outside of it.
    var keepsLinks = false

    @discardableResult
    func output(_ arguments: [String], token: String? = nil) async throws -> String {
        let result = try await runner.run(Command(
            path: finder.path(of: "git") ?? Self.systemGit,
            arguments: arguments,
            environment: environment(token: token),
            usesGitHubAccount: true
        ))
        guard result.hasSucceeded else { throw AuditError.gitFailed(details: Self.reason(in: result.errors)) }
        return result.output
    }

    /// A refused push starts with the address of the repository or with empty lines of GitHub, and explains the refusal
    /// below.
    static func reason(in errors: String) -> String {
        errors.split(whereSeparator: \.isNewline)
            .filter { !$0.hasPrefix("To ") }
            .map { ($0.hasPrefix("remote:") ? $0.dropFirst("remote:".count) : $0).trimmingCharacters(in: .whitespaces) }
            .first { !$0.isEmpty } ?? ""
    }

    /// The token goes through the environment: an argument is visible to every program of the Mac, and a URL is kept in
    /// the clone. The settings of the person are left out, because they can start hooks and filters. The maintenance of
    /// git runs before the command ends: on its own, it would go on after a stop.
    private func environment(token: String?) -> [String: String] {
        let settings = authorization(token: token) + [
            ("core.hooksPath", "/dev/null"),
            ("core.fsmonitor", "false"),
            ("core.symlinks", keepsLinks ? "true" : "false"),
            ("core.quotePath", "false"),
            ("gc.autoDetach", "false"),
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

    private func authorization(token: String?) -> [(String, String)] {
        guard let token else { return [] }
        let credentials = Data("x-access-token:\(token)".utf8).base64EncodedString()
        return [("http.https://github.com/.extraHeader", "Authorization: Basic \(credentials)")]
    }
}
