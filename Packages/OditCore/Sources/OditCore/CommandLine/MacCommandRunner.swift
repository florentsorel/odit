import Foundation

public struct MacCommandRunner: CommandRunner {
    private let searchPath: String
    private let environment: [String: String]
    private let commands: RunningCommands
    private let gracePeriod: Duration

    public init(finder: ExecutableFinder = .mac) {
        self.init(finder: finder, commands: .shared)
    }

    /// A command that is asked to stop has `gracePeriod` to put its files in order before it is killed.
    init(
        finder: ExecutableFinder,
        environment: [String: String] = ProcessInfo.processInfo.environment,
        commands: RunningCommands,
        gracePeriod: Duration = .seconds(3)
    ) {
        self.searchPath = finder.searchPath
        self.environment = environment
        self.commands = commands
        self.gracePeriod = gracePeriod
    }

    @concurrent
    public func run(
        _ command: Command,
        onLine: (@Sendable (String) async -> Void)?
    ) async throws -> CommandResult {
        try Task.checkCancellation()
        let streams = try CommandStreams(input: command.input)
        let process = process(for: command, streams: streams)
        async let _ = streams.followOutput(onLine)
        try await commands.run(RunningCommand(process, gracePeriod: gracePeriod))
        try Task.checkCancellation()
        return CommandResult(
            status: process.terminationStatus,
            output: try streams.text(of: streams.output),
            errors: try streams.text(of: streams.errors)
        )
    }

    private func process(for command: Command, streams: CommandStreams) -> Process {
        let process = Process()
        process.executableURL = URL(filePath: command.path)
        process.arguments = command.arguments
        process.environment = environment(of: command)
        process.currentDirectoryURL = command.folder
        process.standardInput = streams.input
        process.standardOutput = streams.output
        process.standardError = streams.errors
        return process
    }

    private func environment(of command: Command) -> [String: String] {
        let inherited = command.usesGitHubAccount ? environment : environment.withoutGitHubAccess
        return inherited
            .merging(["PATH": searchPath]) { $1 }
            .merging(command.environment) { $1 }
    }
}
