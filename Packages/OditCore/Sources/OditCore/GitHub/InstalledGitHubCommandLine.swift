import Foundation

public struct InstalledGitHubCommandLine: GitHubCommandLine {
    public static let command = "gh"

    private let finder: ExecutableFinder

    public init(finder: ExecutableFinder = .mac) {
        self.finder = finder
    }

    public func token() async throws -> String {
        guard let path = finder.path(of: Self.command) else {
            throw GitHubError.commandLineNotFound
        }
        let output = try await Process.output(of: URL(filePath: path), arguments: ["auth", "token", "--hostname", "github.com"])
        guard let token = output?.trimmingCharacters(in: .whitespacesAndNewlines), !token.isEmpty else {
            throw GitHubError.commandLineSignedOut
        }
        return token
    }
}
