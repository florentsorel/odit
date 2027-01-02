import Foundation
@testable import OditCore

/// A real repository in a temporary folder, in place of GitHub.
final class GitFixture: Sendable {
    let folder = FileManager.default.temporaryDirectory.appending(path: "odit-git-\(UUID().uuidString)")
    let runner = MacCommandRunner(finder: ExecutableFinder(folders: []) { _ in false })

    var origin: URL { folder.appending(path: "origin") }
    var folders: FixFolders { FixFolders(root: folder.appending(path: "odit")) }

    init() async throws {
        try FileManager.default.createDirectory(at: origin, withIntermediateDirectories: true)
        try await git("init", "--quiet", "--initial-branch", "trunk")
        try await commit("one\n", to: "main.txt")
    }

    deinit {
        try? FileManager.default.removeItem(at: folder)
    }

    func commit(_ text: String, to file: String) async throws {
        try Data(text.utf8).write(to: origin.appending(path: file))
        try await git("add", "--all")
        try await git("-c", "user.name=Test", "-c", "user.email=test@example.com", "commit", "--quiet", "-m", "change")
    }

    func head(of branch: String) async throws -> String {
        try await git("rev-parse", branch).trimmingCharacters(in: .newlines)
    }

    func log(_ branch: String) async throws -> [String] {
        try await git("log", "--format=%an <%ae> %s", branch).split(separator: "\n").map(String.init)
    }

    @discardableResult
    func git(_ arguments: String...) async throws -> String {
        let command = Command(path: "/usr/bin/git", arguments: ["-C", origin.path()] + arguments)
        let result = try await runner.run(command)
        guard result.hasSucceeded else { throw AuditError.gitFailed(details: result.errors) }
        return result.output
    }

    func text(of file: URL) -> String? {
        try? String(contentsOf: file, encoding: .utf8)
    }
}
