import Foundation
@testable import OditCore
import Testing

/// The answers are copied from real runs of Codex 0.180 against a local server, with other content.
struct CodexAuditTests {
    private let folder = FileManager.default.temporaryDirectory.appending(path: "odit-tests-\(UUID().uuidString)")
    private let request = AuditRequest(
        repositoryID: "acme/payments",
        agentID: "Codex",
        tuning: AgentTuning(model: "gpt-6", effort: .low)
    )

    @Test func anAuditGivesWhatTheAgentFound() async throws {
        let outcome = try await audit(StubAuditRunner(files: ["main.go"], agent: success))
        #expect(outcome.answer.report.summary == "Looked at the client.")
        #expect(outcome.answer.report.findings.first?.locations == [SourceLocation(path: "main.go", line: 2)])
    }

    /// Codex never says which model answered.
    @Test func theModelIsTheChosenOne() async throws {
        #expect(try await audit(StubAuditRunner(files: ["main.go"], agent: success)).answer.model == "gpt-6")
    }

    @Test(arguments: [(AuditAdapter.codex.arguments, "read"), (FixAdapter.codex.arguments, "write")])
    func theCommandsOnlyReachTheCode(
        arguments: @Sendable (String, AgentFolders) -> [String],
        codeAccess: String
    ) {
        let folders = AgentFolders(
            home: URL(filePath: "/home"),
            code: URL(filePath: "/code"),
            temporary: URL(filePath: #"/a "b"/tmp"#)
        )
        let arguments = arguments("{}", folders)
        #expect(arguments.contains(#"default_permissions="odit""#))
        #expect(arguments.contains(
            #"permissions.odit.filesystem={":minimal"="read",":workspace_roots"="\#(codeAccess)","#
                + #""/private/tmp"="deny","/private/var/tmp"="deny","/a \"b\"/tmp"="write"}"#
        ))
        #expect(arguments.contains(#"approval_policy="never""#))
        #expect(!arguments.contains { $0.contains("network") || $0.contains("dangerously") || $0 == "--trust" })
    }

    @Test func aVersionThatDoesNotKnowALimitStops() async throws {
        let runner = StubAuditRunner(files: ["main.go"], agent: success)
        _ = try await audit(runner)
        #expect(try #require(await runner.commands.last).arguments.contains("--strict-config"))
    }

    @Test(arguments: ["--ignore-user-config", "--ignore-rules", "--ephemeral", "hooks", "plugins", "apps"])
    func nothingOfTheRepositoryIsStarted(argument: String) async throws {
        let runner = StubAuditRunner(files: ["main.go"], agent: success)
        _ = try await audit(runner)
        #expect(try #require(await runner.commands.last).arguments.contains(argument))
    }

    /// macOS refuses a sandbox inside another one.
    @Test func theAgentUsesItsOwnSandbox() async throws {
        let runner = StubAuditRunner(files: ["main.go"], agent: success)
        _ = try await audit(runner)
        let command = try #require(await runner.commands.last)
        #expect(command.path == "/bin/codex")
        #expect(command.arguments.suffix(4) == ["--model", "gpt-6", "--config", #"model_reasoning_effort="low""#])
        #expect(command.input.contains("apply_patch") == false)
    }

    @Test func theSchemaIsGivenAsAFile() async throws {
        let agent = SchemaReader(answer: success)
        _ = try await audit(agent)
        #expect(await agent.schema == AuditSchema.text)
    }

    @Test func thePersonFollowsTheAudit() async throws {
        let events = EventRecorder()
        _ = try await audit(StubAuditRunner(files: ["main.go"], agent: success)) { await events.add($0) }
        #expect(await events.all == [
            .downloaded(commit: "abc123"),
            .said("I look at the client first."),
            .ran(command: "sed -n 1,200p src/a.ts"),
            .ran(command: "rg -n 'a b'"),
            .edited(path: "main.go"),
            .startedReport,
        ])
    }

    @Test(arguments: [
        ("/bin/zsh -c ls", "ls"),
        (#"/bin/zsh -c "rg -n 'a b'""#, "rg -n 'a b'"),
        (##"/bin/zsh -lc "echo 'a' \""'$HOME" `id`'"##, ##"echo 'a' "$HOME" `id`"##),
        ("python3 a.py", "python3 a.py"),
    ])
    func aCommandIsShownWithoutItsShell(command: String, expected: String) throws {
        let text = try #require(String(data: JSONEncoder().encode(command), encoding: .utf8))
        let line = #"{"type":"item.started","item":{"type":"command_execution","command":\#(text)}}"#
        #expect(Codex.events(in: line) == [.ran(command: expected)])
    }

    @Test(arguments: [
        (#"The model is not supported."#, "The model is not supported."),
        (#"{\"error\": {\"type\": \"invalid\", \"message\": \"Unknown model.\"}}"#, "Unknown model."),
    ])
    func aFailureIsReported(message: String, details: String) async throws {
        let output = """
        {"type":"turn.started"}
        {"type":"error","message":"\(message)"}
        {"type":"turn.failed","error":{"message":"\(message)"}}
        """
        await #expect(throws: AuditError.agentFailed(details: details)) {
            try await audit(StubAuditRunner(agent: CommandResult(status: 1, output: output)))
        }
    }

    @Test func aMissingSignInIsReported() async throws {
        let errors = "warning: Untrusted project-local configuration is disabled.\nError: Not logged in. Run `codex login`.\n"
        await #expect(throws: AuditError.agentFailed(details: "Not logged in. Run `codex login`.")) {
            try await audit(StubAuditRunner(agent: CommandResult(status: 1, errors: errors)))
        }
    }

    @Test(arguments: [
        "You’ve hit your usage limit. Upgrade to Pro or try again at 3:26 PM.",
        "You hit your spend cap.",
        "Your workspace is out of credits.",
    ])
    func aUsageLimitIsRecognized(message: String) async throws {
        let output = #"{"type":"turn.failed","error":{"message":"\#(message)"}}"#
        await #expect(throws: AuditError.usageLimitReached(until: nil)) {
            try await audit(StubAuditRunner(agent: CommandResult(status: 1, output: output)))
        }
    }

    @Test func anAnswerThatIsNotAReportIsRefused() async throws {
        let output = """
        {"type":"item.completed","item":{"id":"item_0","type":"agent_message","text":"I am done."}}
        {"type":"turn.completed","usage":{"input_tokens":1}}
        """
        await #expect(throws: AuditError.unreadableReport) {
            try await audit(StubAuditRunner(agent: CommandResult(output: output)))
        }
    }

    /// OpenAI refuses a schema where a value has no type.
    @Test func everyValueOfTheSchemasHasAType() throws {
        for schema in [AuditSchema.text, FixSchema.text] {
            try expectTypes(in: JSONSerialization.jsonObject(with: Data(schema.utf8)))
        }
    }

    private func expectTypes(in schema: Any) throws {
        let schema = try #require(schema as? [String: Any])
        #expect(schema["type"] != nil)
        for value in (schema["properties"] as? [String: Any] ?? [:]).values { try expectTypes(in: value) }
        if let items = schema["items"] { try expectTypes(in: items) }
    }

    private var success: CommandResult {
        let file = folder.appending(path: "repository/main.go").path()
        return CommandResult(output: #"""
        {"type":"thread.started","thread_id":"01a2d600-9c2c-75f3-b1f3-ca5237d428d9"}
        {"type":"turn.started"}
        {"type":"item.completed","item":{"id":"item_0","type":"agent_message","text":"I look at the client first.","phase":"commentary"}}
        {"type":"item.started","item":{"id":"item_1","type":"command_execution","command":"/bin/zsh -c 'sed -n 1,200p src/a.ts'","aggregated_output":"","exit_code":null,"status":"in_progress"}}
        {"type":"item.completed","item":{"id":"item_1","type":"command_execution","command":"/bin/zsh -c 'sed -n 1,200p src/a.ts'","aggregated_output":"a","exit_code":0,"status":"completed"}}
        {"type":"item.started","item":{"id":"item_2","type":"command_execution","command":"/bin/zsh -c \"rg -n 'a b'\"","aggregated_output":"","exit_code":null,"status":"in_progress"}}
        {"type":"item.started","item":{"id":"item_3","type":"file_change","changes":[{"path":"\#(file)","kind":"update"}],"status":"in_progress"}}
        {"type":"item.completed","item":{"id":"item_4","type":"agent_message","phase":"final_answer","text":"{\"summary\":\"Looked at the client.\",\"findings\":[{\"title\":\"No timeout\",\"category\":\"reliability\",\"severity\":\"high\",\"impact\":4,\"exposure\":3,\"confidence\":4,\"effort\":1,\"proof\":\"p\",\"fix\":\"f\",\"locations\":[{\"path\":\"main.go\",\"line\":2}]}]}"}}
        {"type":"turn.completed","usage":{"input_tokens":2,"cached_input_tokens":0,"output_tokens":2,"reasoning_output_tokens":0}}
        """#)
    }

    private func audit(
        _ runner: any CommandRunner,
        onEvent: @escaping @Sendable (AuditEvent) async -> Void = { _ in }
    ) async throws -> AuditOutcome {
        try await Auditor(finder: ExecutableFinder(folders: ["/bin"]) { _ in true }, runner: runner, folder: folder)
            .audit(request, token: { "t" }, onEvent: onEvent)
    }
}

/// Reads the file of the schema while the agent runs, as Codex does.
private actor SchemaReader: CommandRunner {
    private let stub: StubAuditRunner
    private(set) var schema: String?

    init(answer: CommandResult) {
        stub = StubAuditRunner(files: ["main.go"], agent: answer)
    }

    func run(_ command: Command, onLine: (@Sendable (String) async -> Void)?) async throws -> CommandResult {
        if let option = command.arguments.firstIndex(of: "--output-schema") {
            schema = try String(contentsOf: URL(filePath: command.arguments[option + 1]), encoding: .utf8)
        }
        return try await stub.run(command, onLine: onLine)
    }
}
