import Foundation

public struct MacCommandRunner: CommandRunner {
    private let searchPath: String

    public init(finder: ExecutableFinder = .mac) {
        searchPath = finder.searchPath
    }

    public func run(
        _ command: Command,
        onLine: (@Sendable (String) async -> Void)?
    ) async throws -> CommandResult {
        try Task.checkCancellation()
        let streams = try CommandStreams(input: command.input)
        let process = process(for: command, streams: streams)
        async let _ = streams.followOutput(onLine)
        try await withTaskCancellationHandler {
            try await waitForExit(of: process)
        } onCancel: {
            if process.isRunning { process.terminate() }
        }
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
        process.environment = ProcessInfo.processInfo.environment
            .merging(["PATH": searchPath]) { $1 }
            .merging(command.environment) { $1 }
        process.currentDirectoryURL = command.folder
        process.standardInput = streams.input
        process.standardOutput = streams.output
        process.standardError = streams.errors
        return process
    }

    private func waitForExit(of process: Process) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
            process.terminationHandler = { _ in continuation.resume() }
            do {
                try process.run()
                if Task.isCancelled { process.terminate() }
            } catch {
                process.terminationHandler = nil
                continuation.resume(throwing: error)
            }
        }
    }
}
