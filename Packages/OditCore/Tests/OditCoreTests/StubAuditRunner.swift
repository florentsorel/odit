import Foundation
import OditCore

/// Stands for git and the agent: cloning writes the given files, and the agent gives the given answer.
actor StubAuditRunner: CommandRunner {
    private let files: [String]
    private let clone: CommandResult
    private let agent: CommandResult
    private(set) var commands: [Command] = []

    init(files: [String] = [], clone: CommandResult = CommandResult(), agent: CommandResult = CommandResult()) {
        self.files = files
        self.clone = clone
        self.agent = agent
    }

    func run(_ command: Command, onLine: (@Sendable (String) async -> Void)?) async throws -> CommandResult {
        commands.append(command)
        if command.arguments.first == "clone" {
            try writeFiles(in: URL(filePath: command.arguments.last!))
            return clone
        }
        if command.arguments.contains("rev-parse") { return CommandResult(output: "abc123\n") }
        if command.arguments.contains("ls-files") { return CommandResult(output: files.joined(separator: "\n")) }
        for line in agent.output.split(separator: "\n") {
            await onLine?(String(line))
        }
        return agent
    }

    private func writeFiles(in folder: URL) throws {
        for file in files {
            let url = folder.appending(path: file)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data("content".utf8).write(to: url)
        }
    }
}
