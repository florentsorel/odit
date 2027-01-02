import Foundation
import Synchronization

final class RunningCommand: Sendable {
    private enum State {
        case ready
        case running
        case stopping(Task<Void, Never>)
        case stopped
    }

    private static let checkInterval = Duration.milliseconds(50)
    /// A process can be stuck in the system and survive even this.
    private static let killAttempts = 20

    private let process: Process
    private let gracePeriod: Duration
    private let processes: @Sendable () -> [SystemProcess]?
    private let state = Mutex(State.ready)

    init(
        _ process: Process,
        gracePeriod: Duration,
        processes: @escaping @Sendable () -> [SystemProcess]? = SystemProcess.all
    ) {
        self.process = process
        self.gracePeriod = gracePeriod
        self.processes = processes
    }

    /// Returns once nothing of the command is left, whether it was stopped or ended by itself.
    func run() async throws {
        try await withTaskCancellationHandler {
            try await waitForExit()
        } onCancel: {
            stop()
        }
        if case .stopping(let end) = state.withLock({ $0 }) {
            await end.value
        }
        await stopLeftovers().value
        guard case .running = state.withLock({ $0 }) else { throw CancellationError() }
    }

    func stop() {
        state.withLock { state in
            switch state {
            case .ready:
                state = .stopped
            case .running:
                state = .stopping(process.isRunning ? stopFamily(of: process.processIdentifier) : Task {})
            case .stopping, .stopped:
                break
            }
        }
    }

    private func waitForExit() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
            process.terminationHandler = { _ in continuation.resume() }
            do {
                try start()
            } catch {
                process.terminationHandler = nil
                continuation.resume(throwing: error)
            }
        }
    }

    private func start() throws {
        try state.withLock { state in
            guard case .ready = state else { throw CancellationError() }
            try process.run()
            state = .running
        }
    }

    private func stopFamily(of root: pid_t) -> Task<Void, Never> {
        var family = ProcessFamily(root: root)
        family.update(from: processes())
        return stop(family)
    }

    /// A command can end before the processes it started. Its own number is free by then, so only what a list shows is
    /// stopped.
    private func stopLeftovers() -> Task<Void, Never> {
        guard let processes = processes() else { return Task {} }
        var family = ProcessFamily(root: process.processIdentifier)
        family.update(from: processes)
        return family.members.isEmpty ? Task {} : stop(family)
    }

    /// In a task of its own: in the one that is stopped, every wait would end at once.
    private func stop(_ family: ProcessFamily) -> Task<Void, Never> {
        Task.detached { [gracePeriod, processes] in
            var family = family
            family.send(SIGTERM)
            let deadline = ContinuousClock.now + gracePeriod
            while !family.members.isEmpty, ContinuousClock.now < deadline {
                try? await Task.sleep(for: Self.checkInterval)
                family.update(from: processes())
            }
            for _ in 0..<Self.killAttempts where !family.members.isEmpty {
                family.send(SIGKILL)
                try? await Task.sleep(for: Self.checkInterval)
                family.update(from: processes())
            }
        }
    }
}
