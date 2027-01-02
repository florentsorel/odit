import Foundation
import OditCore
import Testing

struct WorkspaceQueueTests {
    private var workspace = Workspace(
        organizations: [Organization(id: "acme")],
        repositories: [
            Repository(organizationID: "acme", name: "a"),
            Repository(organizationID: "acme", name: "b", isPriority: true),
            Repository(organizationID: "acme", name: "c", mode: .manual),
            Repository(organizationID: "acme", name: "ignored", isIncluded: false),
        ],
        findings: []
    )

    @Test mutating func theQueueKeepsTheOrderItWasFilled() {
        queue("c", "a", "b")
        #expect(workspace.queuedRepositories.map(\.name) == ["c", "a", "b"])
        #expect(workspace.queuePosition(of: "acme/a") == 2)
        #expect(next(draws: 20) == ["c": 20])
    }

    @Test mutating func leavingAndComingBackGoesToTheEnd() {
        queue("a", "b", "a", "a")
        #expect(workspace.queuedRepositories.map(\.name) == ["b", "a"])
    }

    @Test mutating func theQueueCanBeReordered() {
        queue("a", "b")
        workspace.reorderQueue(["acme/b", "acme/a"])
        #expect(workspace.queuedRepositories.map(\.name) == ["b", "a"])
    }

    @Test mutating func aRepositoryNoLongerAuditedIsSkipped() {
        queue("a", "b")
        workspace.updateRepository(id: "acme/a") { $0.isIncluded = false }
        #expect(workspace.queuePosition(of: "acme/b") == 1)
        #expect(next(draws: 1) == ["b": 1])
    }

    @Test func anEmptyQueueDrawsAmongAutomaticRepositories() {
        let draws = next(draws: 4000)
        #expect(Set(draws.keys) == ["a", "b"])
        #expect((2800...3200).contains(draws["b", default: 0]))
    }

    @Test mutating func nothingIsDrawnWithoutAutomaticRepository() {
        for id in ["acme/a", "acme/b"] {
            workspace.updateRepository(id: id) { $0.mode = .manual }
        }
        #expect(next(draws: 1).isEmpty)
    }

    @Test mutating func theLastRepositoryIsTakenAgainOnlyWithoutAnother() {
        #expect(next(draws: 20, after: "acme/b") == ["a": 20])
        queue("a", "c")
        #expect(next(draws: 20, after: "acme/a") == ["c": 20])
        queue("c")
        #expect(next(draws: 20, after: "acme/a") == ["b": 20])
        workspace.updateRepository(id: "acme/b") { $0.mode = .manual }
        #expect(next(draws: 20, after: "acme/a") == ["a": 20])
        queue("a")
        #expect(next(draws: 20, after: "acme/a") == ["a": 20])
    }

    @Test mutating func thereIsANextRepositoryInTheQueueOrTheDraw() {
        #expect(workspace.hasNextRepository)
        for id in ["acme/a", "acme/b"] {
            workspace.updateRepository(id: id) { $0.mode = .manual }
        }
        #expect(!workspace.hasNextRepository)
        queue("c")
        #expect(workspace.hasNextRepository)
    }

    @Test(arguments: [
        AuditError.usageLimitReached(until: nil), .gitHub(.offline), .agentNotFound,
        .gitFailed(details: "fatal: unable to access 'https://github.com/acme/a/': Could not resolve host: github.com"),
        .agentFailed(details: "Unable to connect to API. Check your internet connection"),
        .agentFailed(details: "Connection lost mid-response"), .foreignRepository(path: "a/.git", isFixKept: true),
    ])
    mutating func whatComesFromOutsideLeavesTheQueueAsItIs(error: AuditError) {
        queue("a", "b")
        for _ in 1...3 {
            workspace.recordFailure(error, of: AuditRequest(repositoryID: "acme/a", agentID: "Claude Code"), at: .now)
        }
        #expect(workspace.queuedRepositories.map(\.name) == ["a", "b"])
        #expect(workspace.failedAudits.count == 3)
    }

    @Test(arguments: [("a", ["b", "c", "a"]), ("c", ["a", "b", "c"]), ("ignored", ["a", "b", "c"])])
    mutating func aFailureGoesToTheEndOfTheQueue(name: String, expected: [String]) {
        queue("a", "b", "c")
        let request = AuditRequest(repositoryID: "acme/\(name)", agentID: "Claude Code")
        workspace.recordFailure(.unreadableReport, of: request, at: .now)
        #expect(workspace.queuedRepositories.map(\.name) == expected)
    }

    private mutating func queue(_ names: String...) {
        for name in names {
            workspace.toggleQueue(for: "acme/\(name)")
        }
    }

    private func next(draws: Int, after lastID: Repository.ID? = nil) -> [String: Int] {
        var generator = SeededGenerator()
        let names = (0..<draws).compactMap { _ in workspace.nextRepository(after: lastID, at: .now, using: &generator)?.name }
        return Dictionary(names.map { ($0, 1) }, uniquingKeysWith: +)
    }
}
