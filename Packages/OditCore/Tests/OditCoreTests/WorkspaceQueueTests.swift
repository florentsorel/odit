import OditCore
import Testing

struct WorkspaceQueueTests {
    private var workspace = Workspace(
        organizations: [Organization(id: "acme", isSelected: true)],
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

    private mutating func queue(_ names: String...) {
        for name in names {
            workspace.toggleQueue(for: "acme/\(name)")
        }
    }

    private func next(draws: Int) -> [String: Int] {
        var generator = SeededGenerator()
        let names = (0..<draws).compactMap { _ in workspace.nextRepository(using: &generator)?.name }
        return Dictionary(names.map { ($0, 1) }, uniquingKeysWith: +)
    }
}
