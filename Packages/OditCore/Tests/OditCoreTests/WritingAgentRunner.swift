import Foundation
import OditCore

/// Lets git work for real and stands for the agent, which writes the given files where it is started.
struct WritingAgentRunner: CommandRunner {
    let git: any CommandRunner
    var agent: (any CommandRunner)?
    var files: [String: String] = [:]
    var answer = CommandResult(output: """
    {"type":"system","subtype":"init","model":"claude-opus"}
    {"type":"assistant","message":{"content":[{"type":"tool_use","name":"Edit","input":{"file_path":"main.txt"}}]}}
    {"type":"result","is_error":false,"structured_output":{"title":"fix: change the text","summary":"Changed the text."}}
    """)

    func run(_ command: Command, onLine: (@Sendable (String) async -> Void)?) async throws -> CommandResult {
        guard command.path == "/bin/claude" else { return try await git.run(command, onLine: onLine) }
        if let agent { return try await agent.run(command, onLine: onLine) }
        for (name, text) in files {
            try Data(text.utf8).write(to: command.folder!.appending(path: name))
        }
        for line in answer.output.split(separator: "\n") {
            await onLine?(String(line))
        }
        return answer
    }
}
