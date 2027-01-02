import OditCore

/// Stands for a command that never ends by itself.
actor EndlessRunner: CommandRunner {
    private let starts = AsyncStream.makeStream(of: Void.self)
    private(set) var isStopped = false

    func run(_ command: Command, onLine: (@Sendable (String) async -> Void)?) async throws -> CommandResult {
        starts.continuation.yield()
        defer { isStopped = true }
        try await Task.sleep(for: .seconds(3600))
        return CommandResult()
    }

    nonisolated func waitForStart() async {
        _ = await starts.stream.first { _ in true }
    }
}
