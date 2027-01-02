import OditCore
import Testing

struct AuditProgressTests {
    @Test func theStepsFollowTheAudit() {
        var progress = AuditProgress()
        #expect(progress.step == .download)
        progress.add(.downloaded(commit: "abc123"))
        #expect(progress.step == .reading)
        progress.add(.read(path: "a"))
        #expect(progress.step == .reading)
        progress.add(.startedReport)
        #expect(progress.step == .report)
    }

    @Test func readsInARowAreOneEntry() {
        let progress = progress(.read(path: "a"), .read(path: "b"), .read(path: "b"), .said("Now c."), .read(path: "c"))
        #expect(progress.entries.map(\.content) == [
            .read(paths: ["a", "b"]), .said("Now c."), .read(paths: ["c"]),
        ])
        #expect(progress.entries.map(\.id) == [0, 1, 2])
    }

    @Test func searchesInARowAreOneEntry() {
        let progress = progress(.searched(pattern: "x"), .searched(pattern: "y"))
        #expect(progress.entries.map(\.content) == [.searched(patterns: ["x", "y"])])
    }

    @Test func aSentenceInPiecesIsOneEntry() {
        let pieces = progress(.continued("\n"), .continued("I look"), .continued(" for."), .read(path: "a"))
        #expect(pieces.entries.map(\.content) == [.said("I look for."), .read(paths: ["a"])])
    }

    @Test func theTextOfTheReportIsLeftOut() {
        #expect(progress(.startedReport, .continued("\"findings\": []")).entries.isEmpty)
    }

    @Test func editsInARowAreOneEntry() {
        let edits = progress(.edited(path: "a"), .edited(path: "b"), .edited(path: "a"))
        #expect(edits.entries.map(\.content) == [.edited(paths: ["a", "b"])])
    }

    @Test func commandsInARowAreOneEntry() {
        let commands = progress(.ran(command: "ls"), .ran(command: "rg a"), .said("Found."), .ran(command: "ls"))
        #expect(commands.entries.map(\.content) == [.ran(commands: ["ls", "rg a"]), .said("Found."), .ran(commands: ["ls"])])
    }

    @Test func aFileReadTwiceCountsOnce() {
        #expect(progress(.read(path: "a"), .said("Again."), .read(path: "a")).readFileCount == 1)
    }

    private func progress(_ events: AuditEvent...) -> AuditProgress {
        events.reduce(into: AuditProgress()) { $0.add($1) }
    }
}
