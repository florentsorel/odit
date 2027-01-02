import Darwin
import OditCore
import Synchronization

/// Notes whether each command was asked from the main thread.
final class ThreadRecorder: CommandRunner {
    private let runner: any CommandRunner
    private let uses = Mutex<[Bool]>([])

    var mainThreadUses: [Bool] { uses.withLock { $0 } }

    init(runner: any CommandRunner) {
        self.runner = runner
    }

    func run(_ command: Command, onLine: (@Sendable (String) async -> Void)?) async throws -> CommandResult {
        let isMainThread = pthread_main_np() != 0
        uses.withLock { $0.append(isMainThread) }
        return try await runner.run(command, onLine: onLine)
    }
}
