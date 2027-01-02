import OditCore

actor CommandRecorder: CommandRunner {
    private let result: CommandResult
    private(set) var commands: [Command] = []

    init(result: CommandResult) {
        self.result = result
    }

    func run(_ command: Command, onLine: (@Sendable (String) async -> Void)?) async throws -> CommandResult {
        commands.append(command)
        return result
    }
}
