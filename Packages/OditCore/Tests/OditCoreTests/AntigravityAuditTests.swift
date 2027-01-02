import Foundation
import OditCore
import Testing

/// The answers are copied from a real run, with other content.
struct AntigravityAuditTests {
    private let folder = FileManager.default.temporaryDirectory.appending(path: "odit-tests-\(UUID().uuidString)")
    private let request = AuditRequest(
        repositoryID: "acme/payments",
        agentID: "Antigravity",
        tuning: AgentTuning(model: "gemini", effort: .low)
    )

    @Test func anAuditGivesWhatTheAgentFound() async throws {
        let outcome = try await audit(StubAuditRunner(files: ["main.go"], agent: success))
        #expect(outcome.answer.model == "gemini-4")
        #expect(outcome.answer.report.summary == "Looked at the client.")
        #expect(outcome.answer.report.findings.first?.locations == [SourceLocation(path: "main.go", line: 2)])
    }

    @Test func theAgentIsKeptInTheSandbox() async throws {
        let runner = StubAuditRunner(files: ["main.go"], agent: success)
        _ = try await audit(runner)
        let command = try #require(await runner.commands.last)
        #expect(command.path == "/usr/bin/sandbox-exec")
        #expect(command.arguments[2] == "/bin/agy")
        #expect(command.arguments[1].contains("(deny process-exec*)"))
        #expect(command.arguments.suffix(4) == ["--model", "gemini", "--effort", "low"])
        #expect(command.environment["TMPDIR"] == folder.appending(path: "temporary").path())
    }

    @Test func theAgentIsToldWhatItCanUse() async throws {
        let runner = StubAuditRunner(files: ["main.go", "src/client.go"], agent: success)
        _ = try await audit(runner)
        let input = try #require(await runner.commands.last?.input)
        #expect(input.contains("grep_search"))
        #expect(input.contains("main.go\nsrc/client.go"))
    }

    @Test func thePersonFollowsTheAudit() async throws {
        let events = EventRecorder()
        _ = try await audit(StubAuditRunner(files: ["main.go"], agent: success)) { await events.add($0) }
        #expect(await events.all == [
            .downloaded(commit: "abc123"),
            .continued("I look for"),
            .continued(" timeouts."),
            .read(path: "main.go"),
            .searched(pattern: "timeout"),
            .startedReport,
        ])
    }

    @Test func aFailureIsReported() async throws {
        let answer = CommandResult(status: 1, output: #"{"event":"result","result":{"status":"ERROR","error":"interrupted"}}"#)
        await #expect(throws: AuditError.agentFailed(details: "interrupted")) {
            try await audit(StubAuditRunner(agent: answer))
        }
    }

    @Test(arguments: [
        "5-hour usage limit reached", "You have exhausted your quota on this model.", "individual quota reached",
        "RESOURCE_EXHAUSTED",
    ])
    func aUsageLimitIsRecognized(message: String) async throws {
        let output = #"{"event":"result","result":{"status":"ERROR","error":"\#(message)"}}"#
        await #expect(throws: AuditError.usageLimitReached(until: nil)) {
            try await audit(StubAuditRunner(agent: CommandResult(status: 1, output: output)))
        }
    }

    private var success: CommandResult {
        let file = folder.appending(path: "repository/main.go").path()
        return CommandResult(output: """
        {"event":"init","init":{"model":"gemini-4","permission_mode":"request-review"}}
        {"event":"step_update","step_update":{"step_index":0,"state":"DONE","step_type":"user_input"}}
        {"event":"step_update","step_update":{"state":"ACTIVE","step_type":"agent_response","text_delta":"I look for"}}
        {"event":"step_update","step_update":{"state":"DONE","step_type":"agent_response","text_delta":" timeouts."}}
        {"event":"step_update","step_update":{"state":"ACTIVE","step_type":"tool","tool_name":"read_file",\
        "tool_info":{"name":"read_file","parameters":{"Path":"\(file)"}}}}
        {"event":"step_update","step_update":{"state":"DONE","step_type":"tool","tool_name":"read_file",\
        "tool_info":{"name":"read_file","parameters":{"Path":"\(file)"},"output":"2 lines"}}}
        {"event":"step_update","step_update":{"state":"ACTIVE","step_type":"tool","tool_name":"grep_search",\
        "tool_info":{"name":"grep_search","parameters":{"Query":"timeout"}}}}
        {"event":"step_update","step_update":{"state":"DONE","step_type":"agent_response","text_delta":"{\\"summary\\":"}}
        {"event":"result","result":{"status":"SUCCESS","response":"","structured_output":\
        {"summary":"Looked at the client.","findings":[{"title":"No timeout","category":"reliability","severity":"high",\
        "impact":4,"exposure":3,"confidence":4,"effort":1,"proof":"p","fix":"f",\
        "locations":[{"path":"main.go","line":2}]}]}}}
        """)
    }

    private func audit(
        _ runner: StubAuditRunner,
        onEvent: @escaping @Sendable (AuditEvent) async -> Void = { _ in }
    ) async throws -> AuditOutcome {
        try await Auditor(finder: ExecutableFinder(folders: ["/bin"]) { _ in true }, runner: runner, folder: folder)
            .audit(request, token: { "t" }, onEvent: onEvent)
    }
}
