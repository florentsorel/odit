import Darwin
import Foundation
@testable import OditCore
import Testing

/// These tests start real commands: what matters is what is left of them on the Mac.
@Suite(.timeLimit(.minutes(1)))
struct StoppingCommandsTests {
    private static let stubborn = "trap '' TERM; echo $$; while :; do sleep 1; done"

    private let commands = RunningCommands()

    @Test(arguments: [
        ("a command that ignores the stop", stubborn),
        ("a command whose process ignores the stop", "echo $$; sh -c \"trap '' TERM; echo \\$\\$; exec sleep 600\" & wait"),
        ("a process in a group of its own", "set -m; echo $$; sh -c \"trap '' TERM; echo \\$\\$; exec sleep 600\" & wait"),
    ])
    func nothingIsLeftOfAStoppedCommand(name: String, script: String) async throws {
        let (lines, continuation) = AsyncStream.makeStream(of: String.self)
        let task = Task { try await runner.run(shell(script)) { continuation.yield($0) } }
        let processes = await identifiers(in: lines, count: script == Self.stubborn ? 1 : 2)
        #expect(processes.allSatisfy(isRunning))
        task.cancel()
        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(!processes.contains(where: isRunning))
    }

    @Test func whatACommandLeavesIsStopped() async throws {
        let script = "sh -c \"trap '' TERM; echo \\$\\$; exec sleep 600\" & while ! test -s /dev/fd/1; do sleep 0.01; done; exit 3"
        let result = try await runner.run(shell(script))
        #expect(result.status == 3)
        let left = try #require(pid_t(result.output.trimmingCharacters(in: .newlines)))
        #expect(!isRunning(left))
    }

    @Test func aStubbornCommandIsKilledWithoutAList() async throws {
        let process = Process()
        process.executableURL = URL(filePath: "/bin/sh")
        process.arguments = ["-c", Self.stubborn]
        let output = Pipe()
        process.standardOutput = output
        let command = RunningCommand(process, gracePeriod: .milliseconds(100)) { nil }
        let task = Task { try await command.run() }
        var lines = output.fileHandleForReading.bytes.lines.makeAsyncIterator()
        #expect(try await lines.next() == "\(process.processIdentifier)")
        task.cancel()
        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(process.terminationReason == .uncaughtSignal)
        #expect(process.terminationStatus == SIGKILL)
    }

    @Test func aCommandCanPutItsFilesInOrder() async throws {
        let file = FileManager.default.temporaryDirectory.appending(path: "odit-stop-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: file) }
        let script = "trap 'echo tidy > \"\(file.path())\"; exit' TERM; echo $$; while :; do sleep 0.05; done"
        let (lines, continuation) = AsyncStream.makeStream(of: String.self)
        let patient = MacCommandRunner(finder: finder, commands: commands, gracePeriod: .seconds(30))
        let task = Task { try await patient.run(shell(script)) { continuation.yield($0) } }
        _ = await identifiers(in: lines, count: 1)
        task.cancel()
        _ = await task.result
        #expect(try String(contentsOf: file, encoding: .utf8) == "tidy\n")
    }

    /// The main thread is blocked while the app quits, and the lines of the command go to it.
    @Test @MainActor func nothingIsLeftWhenTheAppQuits() async throws {
        let (lines, continuation) = AsyncStream.makeStream(of: String.self)
        let task = Task.detached { [runner] in
            try await runner.run(shell(Self.stubborn)) { @MainActor in continuation.yield($0) }
        }
        let processes = await identifiers(in: lines, count: 1)
        commands.stopAll()
        #expect(!processes.contains(where: isRunning))
        await #expect(throws: CancellationError.self) { try await task.value }
        await #expect(throws: CancellationError.self) { try await runner.run(shell("echo late")) }
    }

    @Test func quittingWithoutACommandDoesNotWait() {
        let start = ContinuousClock.now
        commands.stopAll()
        #expect(ContinuousClock.now - start < .seconds(1))
    }

    private let finder = ExecutableFinder(folders: []) { _ in false }

    private var runner: MacCommandRunner {
        MacCommandRunner(finder: finder, commands: commands, gracePeriod: .milliseconds(100))
    }

    private func identifiers(in lines: AsyncStream<String>, count: Int) async -> [pid_t] {
        var identifiers: [pid_t] = []
        for await line in lines {
            identifiers += [pid_t(line)].compactMap(\.self)
            if identifiers.count == count { break }
        }
        return identifiers
    }
}

private func shell(_ script: String) -> Command {
    Command(path: "/bin/sh", arguments: ["-c", script])
}

private func isRunning(_ process: pid_t) -> Bool {
    SystemProcess.all()?.contains { $0.id == process } ?? true
}
