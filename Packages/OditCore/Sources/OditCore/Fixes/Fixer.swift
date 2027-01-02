import Foundation

public struct Fixer: Sendable {
    let pullRequests: PullRequestCommandLine
    private let finder: ExecutableFinder
    private let folders: FixFolders
    var workshop: FixWorkshop
    private let home: URL
    private let now: @Sendable () -> Date
    let sleep: @Sendable (Duration) async throws -> Void

    public init(
        finder: ExecutableFinder,
        runner: any CommandRunner,
        folders: FixFolders,
        home: URL = URL(filePath: NSHomeDirectory()),
        now: @escaping @Sendable () -> Date = { .now },
        sleep: @escaping @Sendable (Duration) async throws -> Void = TimeLimit.sleep
    ) {
        self.finder = finder
        self.pullRequests = PullRequestCommandLine(finder: finder, runner: runner)
        self.folders = folders
        self.workshop = FixWorkshop(
            git: GitCommandLine(finder: finder, runner: runner, keepsLinks: true),
            folders: folders
        )
        self.home = home
        self.now = now
        self.sleep = sleep
    }

    @concurrent
    public func fix(
        _ request: FixRequest,
        token: @escaping @Sendable () async throws -> String,
        onEvent: @escaping @Sendable (AuditEvent) async -> Void = { _ in }
    ) async throws -> LocalFix {
        do {
            return try await TimeLimit.fix.applied(sleep: sleep) {
                try await write(request, token: token(), onEvent: onEvent)
            }
        } catch {
            await discard(request.finding)
            if case AuditError.foreignRepository(let path, _) = error {
                throw AuditError.foreignRepository(path: path, isFixKept: false)
            }
            throw error
        }
    }

    @concurrent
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
        let start = try await workshop.prepare(finding, token: token)
        let answer = try await run(
            request,
            startingWith: start,
            instructions: { request.instructions(recentTitles: start.recentTitles, tools: $0) },
            onEvent: onEvent
        )
        guard try await !workshop.changes(of: finding, since: start.commit).isEmpty else {
            throw AuditError.nothingChanged(details: answer.report.summary)
        }
        return LocalFix(
            branch: start.branch,
            baseCommit: start.commit,
            title: answer.report.title?.firstLine,
            summary: answer.report.summary,
            agentID: request.agentID,
            model: answer.model,
            date: now()
        )
    }

    func run(
        _ request: FixRequest,
        startingWith start: FixWorkshop.Start,
        instructions: (ToolInstructions?) -> String,
        onEvent: @escaping @Sendable (AuditEvent) async -> Void
    ) async throws -> AgentAnswer<FixReport> {
        let run = try AgentRun(
            \.fix,
            agentID: request.agentID,
            tuning: request.tuning,
            schema: FixSchema.text,
            finder: finder
        )
        await onEvent(.downloaded(commit: start.commit))
        let temporary = folders.temporary(of: request.finding)
        defer { try? FileManager.default.removeItem(at: temporary) }
        return try await run.start(
            in: AgentFolders(home: home, code: folders.worktree(of: request.finding), temporary: temporary),
            git: workshop.git,
            worktree: workshop.worktree(of: request.finding),
            instructions: instructions,
            onEvent: onEvent
        )
    }
}
