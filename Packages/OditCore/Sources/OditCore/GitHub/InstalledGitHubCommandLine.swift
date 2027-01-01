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
        let output = try await runner.output(of: path, arguments: ["auth", "token", "--hostname", "github.com"])
        guard let token = output?.trimmingCharacters(in: .whitespacesAndNewlines), !token.isEmpty else {
            throw GitHubError.commandLineSignedOut
        }
        return token
    }
}
