import Foundation

public struct InstalledGitHubCommandLine: GitHubCommandLine {
    public static let command = "gh"

    private let finder: ExecutableFinder
    private let runner: any CommandRunner

    public init(finder: ExecutableFinder = .mac, runner: any CommandRunner = MacCommandRunner()) {
        self.finder = finder
        self.runner = runner
    }

    public func token() async throws -> String {
        guard let path = finder.path(of: Self.command) else {
            throw GitHubError.commandLineNotFound
        }
        let result = try await runner.run(Command(
            path: path,
            arguments: ["auth", "token", "--hostname", "github.com"],
            usesGitHubAccount: true
        ))
        let token = result.output.trimmingCharacters(in: .whitespacesAndNewlines)
        guard result.hasSucceeded, !token.isEmpty else { throw GitHubError.commandLineSignedOut }
        return token
    }
}
