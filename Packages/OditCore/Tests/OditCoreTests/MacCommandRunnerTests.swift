import Foundation
import OditCore
import Testing

struct MacCommandRunnerTests {
    private let runner = MacCommandRunner(finder: ExecutableFinder(folders: []) { _ in false })

    @Test func aCommandGetsItsInputItsFolderAndItsEnvironment() async throws {
        let result = try await runner.run(Command(
            path: "/bin/sh",
            arguments: ["-c", "cat; printf ' %s %s' \"$COLOR\" \"$PWD\"; printf oops >&2; exit 3"],
            environment: ["COLOR": "blue"],
            folder: URL(filePath: "/usr"),
            input: "hello"
        ))
        #expect(result == CommandResult(status: 3, output: "hello blue /usr", errors: "oops"))
    }

    @Test func aLongOutputIsReadCompletely() async throws {
        let result = try await runner.run(Command(path: "/usr/bin/seq", arguments: ["1", "50000"]))
        #expect(result.output.split(separator: "\n").count == 50000)
    }

    @Test(.timeLimit(.minutes(1))) func theOutputIsFollowedWhileTheCommandRuns() async throws {
        let (lines, continuation) = AsyncStream.makeStream(of: String.self)
        let command = Command(path: "/bin/sh", arguments: ["-c", "echo first; sleep 600"])
        let task = Task { try await runner.run(command) { continuation.yield($0) } }
        #expect(await lines.first { _ in true } == "first")
        task.cancel()
        await #expect(throws: CancellationError.self) { try await task.value }
    }

    @Test func followingTheOutputDoesNotChangeTheResult() async throws {
        let result = try await runner.run(Command(path: "/usr/bin/seq", arguments: ["1", "50000"])) { _ in }
        #expect(result.output.split(separator: "\n").count == 50000)
    }

    @Test func aMissingCommandThrows() async {
        await #expect(throws: (any Error).self) {
            try await runner.run(Command(path: "/missing", arguments: []))
        }
    }

    @Test(.timeLimit(.minutes(1))) func cancellingStopsTheCommand() async {
        let task = Task { try await runner.run(Command(path: "/bin/sleep", arguments: ["600"])) }
        task.cancel()
        await #expect(throws: CancellationError.self) { try await task.value }
    }
}
