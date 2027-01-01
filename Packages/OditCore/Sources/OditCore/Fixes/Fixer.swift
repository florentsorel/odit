import Foundation

public struct Fixer: Sendable {
    private let finder: ExecutableFinder
    private let folders: FixFolders
    var workshop: FixWorkshop
    private let home: URL
    private let now: @Sendable () -> Date

    public init(
        finder: ExecutableFinder,
        runner: any CommandRunner,
        folders: FixFolders,
        home: URL = URL(filePath: NSHomeDirectory()),
        now: @escaping @Sendable () -> Date = { .now }
    ) {
        self.finder = finder
        self.folders = folders
        self.workshop = FixWorkshop(
            git: GitCommandLine(finder: finder, runner: runner, keepsLinks: true),
            folders: folders
        )
        self.home = home
        self.now = now
    }

    public func fix(
        _ request: FixRequest,
        token: String,
        onEvent: @escaping @Sendable (AuditEvent) async -> Void = { _ in }
    ) async throws -> LocalFix {
        do {
            return try await write(request, token: token, onEvent: onEvent)
        } catch {
            await discard(request.finding)
            throw error
        }
    }

    public func changes(of finding: Finding) async throws -> [FileDiff] {
        guard let fix = finding.localFix else { return [] }
        return try await workshop.changes(of: finding, since: fix.baseCommit)
    }

    /// A stopped fix is cleaned up too, in a task of its own: in the stopped one, every command would stop at once.
    public func discard(_ finding: Finding) async {
        await Task { await workshop.discard(finding) }.value
    }

    private func write(
        _ request: FixRequest,
        token: String,
        onEvent: @escaping @Sendable (AuditEvent) async -> Void
    ) async throws -> LocalFix {
        let finding = request.finding
        let run = try AgentRun(
            \.fix,
            agentID: request.agentID,
            tuning: request.tuning,
            schema: FixSchema.text,
            finder: finder
        )
        let commit = try await workshop.prepare(finding, token: token)
        await onEvent(.downloaded(commit: commit))
        let temporary = folders.temporary(of: finding)
        defer { try? FileManager.default.removeItem(at: temporary) }
        let answer = try await run.start(
            in: AgentFolders(home: home, code: folders.worktree(of: finding), temporary: temporary),
            git: workshop.git,
            instructions: request.instructions,
            onEvent: onEvent
        )
        guard try await !workshop.changes(of: finding, since: commit).isEmpty else {
            throw AuditError.nothingChanged(details: answer.report.summary)
        }
        return LocalFix(
            branch: finding.fixBranch,
            baseCommit: commit,
            summary: answer.report.summary,
            agentID: request.agentID,
            model: answer.model,
            date: now()
        )
    }
}
