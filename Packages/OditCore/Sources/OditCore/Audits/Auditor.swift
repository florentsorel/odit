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
        guard let profile = AgentProfile.profile(of: request.agentID), let adapter = profile.audit else {
            throw AuditError.agentNotSupported
        }
        guard let agentPath = finder.path(of: profile.command) else { throw AuditError.agentNotFound }
        try emptyFolder()
        defer { try? FileManager.default.removeItem(at: folder) }

        let folders = AuditFolders(
            home: home,
            clone: folder.appending(path: "repository"),
            temporary: folder.appending(path: "temporary")
        )
        let cloner = RepositoryCloner(finder: finder, runner: runner)
        let commit = try await cloner.clone(request.repositoryID, token: token, into: folders.clone)
        await onEvent(.downloaded(commit: commit))
        let tools = try await toolInstructions(of: adapter, cloner: cloner, clone: folders.clone)
        let command = try command(
            Command(
                path: agentPath,
                arguments: adapter.arguments(AuditSchema.text) + profile.arguments(for: request.tuning),
                folder: folders.clone,
                input: request.instructions(commit: commit, tools: tools)
            ),
            confinedBy: adapter.sandbox?(folders),
            in: folders
        )
        let result = try await runner.run(command) { line in
            for event in adapter.events(line) {
                await onEvent(event.relative(to: folders.clone))
            }
        }
        var answer = try adapter.read(result)
        answer.report = answer.report.keepingLocations(in: folders.clone)
        return AuditOutcome(commit: commit, answer: answer)
    }

    private func toolInstructions(
        of adapter: AuditAdapter,
        cloner: RepositoryCloner,
        clone: URL
    ) async throws -> ToolInstructions? {
        guard let text = adapter.toolInstructions else { return nil }
        return ToolInstructions(text: text, files: try await cloner.files(in: clone))
    }

    private func command(
        _ command: Command,
        confinedBy sandbox: Sandbox?,
        in folders: AuditFolders
    ) throws -> Command {
        guard let sandbox else { return command }
        try FileManager.default.createDirectory(at: folders.temporary, withIntermediateDirectories: true)
        return sandbox.confine(command.adding(["TMPDIR": folders.temporary.path(percentEncoded: false)]))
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
