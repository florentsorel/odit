import Foundation
import OditCore
import Testing

struct AuditorTests {
    private let folder = FileManager.default.temporaryDirectory.appending(path: "odit-tests-\(UUID().uuidString)")
    private let request = AuditRequest(
        repositoryID: "acme/payments",
        agentID: "Claude Code",
        tuning: AgentTuning(model: "opus", effort: .high)
    )

    @Test func anAuditGivesWhatTheAgentFound() async throws {
        let runner = StubAuditRunner(files: ["src/client.go"], agent: ClaudeCodeAnswer.success(locations: ["src/client.go"]))
        let outcome = try await auditor(runner).audit(request, token: { "secret-token" })
        #expect(outcome.commit == "abc123")
        #expect(outcome.answer.model == "claude-opus")
        #expect(outcome.answer.report.summary == "Looked at the client.")
        #expect(outcome.answer.report.findings.map(\.title) == ["No timeout"])
        #expect(outcome.answer.report.findings.first?.locations == [SourceLocation(path: "src/client.go", line: 12)])
    }

    @Test func theAgentCanOnlyReadTheClone() async throws {
        let runner = StubAuditRunner(agent: ClaudeCodeAnswer.success())
        _ = try await auditor(runner).audit(request, token: { "secret-token" })
        let agent = try #require(await runner.commands.last)
        #expect(agent.path == "/bin/claude")
        #expect(agent.folder == folder.appending(path: "repository"))
        #expect(agent.arguments.contains("--restricted"))
        #expect(agent.arguments.contains("--safe-mode"))
        let tools = try #require(agent.arguments.firstIndex(of: "--tools"))
        #expect(agent.arguments[tools + 1] == "Read,Grep,Glob")
        #expect(agent.arguments.suffix(4) == ["--model", "opus", "--effort", "high"])
    }

    @Test func theTokenIsNeverAnArgumentAndNeverReachesTheAgent() async throws {
        let runner = StubAuditRunner(agent: ClaudeCodeAnswer.success())
        _ = try await auditor(runner).audit(request, token: { "secret-token" })
        let encoded = Data("x-access-token:secret-token".utf8).base64EncodedString()
        let commands = await runner.commands
        #expect(commands[0].environment.values.contains("Authorization: Basic \(encoded)"))
        for command in commands {
            #expect(!(command.arguments + [command.input]).contains { $0.contains("secret-token") || $0.contains(encoded) })
        }
        #expect(commands.dropFirst().allSatisfy { command in
            !command.environment.values.contains { $0.contains(encoded) }
        })
    }

    @Test(arguments: ["missing.go", "../outside.go", "/etc/hosts"])
    func aLocationOutsideTheCloneIsDropped(path: String) async throws {
        let runner = StubAuditRunner(files: ["../outside.go", "main.go"], agent: ClaudeCodeAnswer.success(locations: [path, "main.go"]))
        let outcome = try await auditor(runner).audit(request, token: { "t" })
        #expect(outcome.answer.report.findings.first?.locations.map(\.path) == ["main.go"])
    }

    @Test func nothingIsLeftOnTheDisk() async throws {
        let runner = StubAuditRunner(files: ["main.go"], agent: ClaudeCodeAnswer.success())
        _ = try await auditor(runner).audit(request, token: { "t" })
        #expect(!FileManager.default.fileExists(atPath: folder.path()))
    }

    @Test func thePersonFollowsTheAudit() async throws {
        let clone = folder.appending(path: "repository").path()
        let output = """
        {"type":"assistant","message":{"content":[{"type":"text","text":"I start with the client."}]}}
        {"type":"assistant","message":{"content":[{"type":"tool_use","name":"Grep","input":{"pattern":"timeout"}},\
        {"type":"tool_use","name":"Read","input":{"file_path":"\(clone)/main.go"}}]}}
        {"type":"user","message":{"content":[{"type":"tool_result","content":"secret content"}]}}
        {"type":"user","message":{"content":"plain"}}
        {"type":"stream_event","event":{"type":"content_block_start","content_block":{"type":"tool_use",\
        "name":"StructuredOutput","input":{}}}}
        \(ClaudeCodeAnswer.success().output)
        """
        let events = EventRecorder()
        _ = try await auditor(StubAuditRunner(files: ["main.go"], agent: CommandResult(output: output)))
            .audit(request, token: { "t" }) { await events.add($0) }
        #expect(await events.all == [
            .downloaded(commit: "abc123"),
            .said("I start with the client."),
            .searched(pattern: "timeout"),
            .read(path: "main.go"),
            .startedReport,
        ])
    }

    @Test func onlyGitUsesTheGitHubAccountOfTheApp() async throws {
        let runner = StubAuditRunner(agent: ClaudeCodeAnswer.success())
        _ = try await auditor(runner).audit(request, token: { "t" })
        #expect(await runner.commands.map(\.usesGitHubAccount) == [true, true, false])
    }

    @Test func anAuditThatLastsTooLongIsStopped() async throws {
        let runner = EndlessRunner()
        let auditor = Auditor(finder: finder, runner: runner, folder: folder, sleep: { limit in
            #expect(limit == .seconds(45 * 60))
            await runner.waitForStart()
        })
        await #expect(throws: AuditError.timeLimitReached(.audit)) {
            try await auditor.audit(request, token: { "t" })
        }
        #expect(await runner.isStopped)
        #expect(!FileManager.default.fileExists(atPath: folder.path()))
    }

    @Test @MainActor func theWorkLeavesTheMainThread() async throws {
        let runner = ThreadRecorder(runner: StubAuditRunner(agent: ClaudeCodeAnswer.success()))
        _ = try await auditor(runner).audit(request, token: { "t" })
        #expect(runner.mainThreadUses == [false, false, false])
    }

    @Test func aFailedCloneStopsTheAudit() async throws {
        let runner = StubAuditRunner(clone: CommandResult(status: 128, errors: "fatal: not found\nmore"))
        await #expect(throws: AuditError.gitFailed(details: "fatal: not found")) {
            try await auditor(runner).audit(request, token: { "t" })
        }
        #expect(await runner.commands.count == 1)
    }

    @Test(arguments: [
        (ClaudeCodeAnswer.failure("Limit reached"), AuditError.agentFailed(details: "Limit reached")),
        (ClaudeCodeAnswer.failure("You've hit your session limit · resets 3pm"), .usageLimitReached(until: nil)),
        (
            ClaudeCodeAnswer.failure("Stopped", rateLimit: #"{"status":"rejected","resetsAt":1800000000}"#),
            .usageLimitReached(until: Date(timeIntervalSince1970: 1_800_000_000))
        ),
        (ClaudeCodeAnswer.failure("Stopped", rateLimit: #"{"status":"rejected"}"#), .usageLimitReached(until: nil)),
        (ClaudeCodeAnswer.failure("Stopped", rateLimit: #"{"status":"allowed"}"#), .agentFailed(details: "Stopped")),
        (CommandResult(status: 1, errors: "error: unknown option\n"), .agentFailed(details: "error: unknown option")),
        (CommandResult(output: "not json"), .agentFailed(details: "")),
        (CommandResult(output: #"{"type":"result","is_error":false,"result":"Hello"}"#), .unreadableReport),
    ])
    func aFailedAgentIsReported(answer: CommandResult, expected: AuditError) async throws {
        await #expect(throws: expected) {
            try await auditor(StubAuditRunner(agent: answer)).audit(request, token: { "t" })
        }
    }

    @Test(arguments: [("Gemini CLI", AuditError.agentNotSupported), ("Claude Code", .agentNotFound)])
    func anAuditNeedsAnAgentThatCanOnlyRead(agentID: Agent.ID, expected: AuditError) async throws {
        let runner = StubAuditRunner()
        let auditor = Auditor(finder: ExecutableFinder(folders: []) { _ in false }, runner: runner, folder: folder)
        await #expect(throws: expected) {
            try await auditor.audit(AuditRequest(repositoryID: "acme/payments", agentID: agentID), token: { "t" })
        }
        #expect(await runner.commands.isEmpty)
    }

    private let finder = ExecutableFinder(folders: ["/bin"]) { _ in true }

    private func auditor(_ runner: any CommandRunner) -> Auditor {
        Auditor(finder: finder, runner: runner, folder: folder)
    }
}
