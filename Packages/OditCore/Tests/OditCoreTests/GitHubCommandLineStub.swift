import Foundation
import OditCore

/// Stands for `gh`, lets every other command run, and keeps what it was asked.
actor GitHubCommandLineStub: CommandRunner {
    static let path = "/bin/gh"

    private let others: any CommandRunner
    private var answers: [String: CommandResult] = [
        "auth": CommandResult(output: "gh-token\n"),
        "api": CommandResult(output: #"{"id":42,"login":"octocat","name":"Octo Cat"}"#),
        "pr": CommandResult(output: "https://github.com/acme/payments/pull/7\n"),
    ]
    private(set) var commands: [Command] = []

    init(others: any CommandRunner) {
        self.others = others
    }

    func answer(_ result: CommandResult, to command: String) {
        answers[command] = result
    }

    func run(_ command: Command, onLine: (@Sendable (String) async -> Void)?) async throws -> CommandResult {
        guard command.path == Self.path else { return try await others.run(command, onLine: onLine) }
        commands.append(command)
        return answers[command.arguments.prefix(2).joined(separator: " ")] ?? answers[command.arguments[0]]
            ?? CommandResult(status: 1)
    }
}
