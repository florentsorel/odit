import Foundation

public struct Auditor: Sendable {
    private let finder: ExecutableFinder
    private let runner: any CommandRunner
    private let folder: URL
    private let home: URL

    /// Everything in `folder` is deleted before and after each audit.
    public init(
        finder: ExecutableFinder,
        runner: any CommandRunner,
        folder: URL,
        home: URL = URL(filePath: NSHomeDirectory())
    ) {
        self.finder = finder
        self.runner = runner
        self.folder = folder
        self.home = home
    }

    public func audit(
        _ request: AuditRequest,
        token: String,
        onEvent: @escaping @Sendable (AuditEvent) async -> Void = { _ in }
    ) async throws -> AuditOutcome {
        let run = try AgentRun(
            \.audit,
            agentID: request.agentID,
            tuning: request.tuning,
            schema: AuditSchema.text,
            finder: finder
        )
        try emptyFolder()
        defer { try? FileManager.default.removeItem(at: folder) }

        let folders = AgentFolders(
            home: home,
            code: folder.appending(path: "repository"),
            temporary: folder.appending(path: "temporary")
        )
        let git = GitCommandLine(finder: finder, runner: runner)
        let commit = try await RepositoryCloner(git: git).clone(request.repositoryID, token: token, into: folders.code)
        await onEvent(.downloaded(commit: commit))
        var answer = try await run.start(
            in: folders,
            git: git,
            instructions: { request.instructions(commit: commit, tools: $0) },
            onEvent: onEvent
        )
        answer.report = answer.report.keepingLocations(in: folders.code)
        return AuditOutcome(commit: commit, answer: answer)
    }

    private func emptyFolder() throws {
        if FileManager.default.fileExists(atPath: folder.path(percentEncoded: false)) {
            try FileManager.default.removeItem(at: folder)
        }
        try FileManager.default.createDirectory(
            at: folder,
            withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700]
        )
    }
}
