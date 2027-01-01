import Foundation

public struct Auditor: Sendable {
    private let finder: ExecutableFinder
    private let runner: any CommandRunner
    private let folder: URL

    /// Everything in `folder` is deleted before and after each audit.
    public init(finder: ExecutableFinder, runner: any CommandRunner, folder: URL) {
        self.finder = finder
        self.runner = runner
        self.folder = folder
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

        let clone = folder.appending(path: "repository")
        let commit = try await RepositoryCloner(finder: finder, runner: runner)
            .clone(request.repositoryID, token: token, into: clone)
        await onEvent(.downloaded(commit: commit))
        let command = Command(
            path: agentPath,
            arguments: adapter.arguments(AuditSchema.text) + profile.arguments(for: request.tuning),
            folder: clone,
            input: request.instructions(commit: commit)
        )
        let result = try await runner.run(command) { line in
            for event in adapter.events(line) {
                await onEvent(event.relative(to: clone))
            }
        }
        var answer = try adapter.read(result)
        answer.report = answer.report.keepingLocations(in: clone)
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
