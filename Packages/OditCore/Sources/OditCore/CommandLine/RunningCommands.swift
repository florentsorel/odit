import Foundation
import Synchronization

/// The commands that run now, so that none outlives the app.
public final class RunningCommands: Sendable {
    public static let shared = RunningCommands()

    private struct State {
        var commands: [ObjectIdentifier: RunningCommand] = [:]
        var isClosed = false
    }

    private static let longestStop: TimeInterval = 5
    private let state = Mutex(State())

    public init() {}

    func run(_ command: RunningCommand) async throws {
        try add(command)
        defer { remove(command) }
        try await command.run()
    }

    /// Blocks the thread until everything has stopped, because the app is gone as soon as it has told that it quits.
    /// No command can start afterwards.
    public func stopAll() {
        let commands = state.withLock { state in
            state.isClosed = true
            return state.commands.values
        }
        for command in commands {
            command.stop()
        }
        let deadline = Date.now.addingTimeInterval(Self.longestStop)
        while !isEmpty, Date.now < deadline {
            Thread.sleep(forTimeInterval: 0.02)
        }
    }

    private var isEmpty: Bool {
        state.withLock { $0.commands.isEmpty }
    }

    private func add(_ command: RunningCommand) throws {
        try state.withLock { state in
            guard !state.isClosed else { throw CancellationError() }
            state.commands[ObjectIdentifier(command)] = command
        }
    }

    private func remove(_ command: RunningCommand) {
        _ = state.withLock { $0.commands.removeValue(forKey: ObjectIdentifier(command)) }
    }
}
