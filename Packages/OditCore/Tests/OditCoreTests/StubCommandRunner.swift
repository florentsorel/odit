import OditCore

struct StubCommandRunner: CommandRunner {
    var outputs: [String: String] = [:]

    func run(_ command: Command) async throws -> CommandResult {
        guard let output = outputs[([command.path] + command.arguments).joined(separator: " ")] else {
            return CommandResult(status: 1)
        }
        return CommandResult(output: output)
    }
}
