import Foundation

public struct InstalledGitHubCommandLine: GitHubCommandLine {
    /// An app opened from the Finder does not get the PATH of the shell, so the usual install folders are listed.
    private static let paths = ["/opt/homebrew/bin/gh", "/usr/local/bin/gh", "/opt/local/bin/gh", "~/.local/bin/gh"]

    public init() {}

    public func token() async throws -> String {
        let paths = Self.paths.map { NSString(string: $0).expandingTildeInPath }
        guard let path = paths.first(where: FileManager.default.isExecutableFile) else {
            throw GitHubError.commandLineNotFound
        }
        let output = try await Process.output(of: URL(filePath: path), arguments: ["auth", "token", "--hostname", "github.com"])
        guard let token = output?.trimmingCharacters(in: .whitespacesAndNewlines), !token.isEmpty else {
            throw GitHubError.commandLineSignedOut
        }
        return token
    }
}
