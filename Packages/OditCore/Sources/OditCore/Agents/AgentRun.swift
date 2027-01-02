import Foundation

/// Starts an agent in a folder that holds code, and reads its report.
struct AgentRun<Report: Decodable & Sendable>: Sendable {
    let adapter: AgentAdapter<Report>
    let profile: AgentProfile
    let path: String
    let tuning: AgentTuning
    let schema: String

    init(
        _ adapter: KeyPath<AgentProfile, AgentAdapter<Report>?> & Sendable,
        agentID: Agent.ID,
        tuning: AgentTuning,
        schema: String,
        finder: ExecutableFinder
    ) throws(AuditError) {
        guard let profile = AgentProfile.profile(of: agentID), let adapter = profile[keyPath: adapter] else {
            throw .agentNotSupported
        }
        guard let path = finder.path(of: profile.command) else { throw .agentNotFound }
        self.adapter = adapter
        self.profile = profile
        self.path = path
        self.tuning = tuning
        self.schema = schema
    }

    func start(
        in folders: AgentFolders,
        git: GitCommandLine,
        worktree: GitWorktree? = nil,
        instructions: (ToolInstructions?) -> String,
        onEvent: @escaping @Sendable (AuditEvent) async -> Void
    ) async throws -> AgentAnswer<Report> {
        try prepare(folders.temporary, schemaFile: folders.schemaFile)
        let command = confined(
            Command(
                path: path,
                arguments: adapter.arguments(schema, folders) + profile.arguments(for: tuning),
                folder: folders.code,
                input: instructions(try await toolInstructions(in: folders.code, git: git, worktree: worktree))
            ),
            in: folders
        )
        let result = try await git.runner.run(command) { [adapter] line in
            for event in adapter.events(line) {
                await onEvent(event.relative(to: folders.code))
            }
        }
        let answer = try adapter.read(result)
        return AgentAnswer(report: answer.report, model: answer.model ?? tuning.model)
    }

    private func toolInstructions(
        in code: URL,
        git: GitCommandLine,
        worktree: GitWorktree?
    ) async throws -> ToolInstructions? {
        guard let text = adapter.toolInstructions else { return nil }
        let files = if let worktree {
            try await git.output(["ls-files"], in: worktree)
        } else {
            try await git.output(["-C", code.path(percentEncoded: false), "ls-files"])
        }
        return ToolInstructions(text: text, files: files.split(separator: "\n").map(String.init))
    }

    private func prepare(_ temporary: URL, schemaFile: URL) throws {
        guard adapter.sandbox != nil || adapter.readsSchemaFile else { return }
        try FileManager.default.createDirectory(at: temporary, withIntermediateDirectories: true)
        if adapter.readsSchemaFile { try Data(schema.utf8).write(to: schemaFile) }
    }

    private func confined(_ command: Command, in folders: AgentFolders) -> Command {
        guard let sandbox = adapter.sandbox?(folders) else { return command }
        return sandbox.confine(command.adding(["TMPDIR": folders.temporary.path(percentEncoded: false)]))
    }
}
