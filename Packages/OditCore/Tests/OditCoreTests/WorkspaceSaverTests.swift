import Foundation
@testable import OditCore
import Synchronization
import Testing

struct WorkspaceSaverTests {
    private let disk = StubDisk()
    private var workspace = Fixtures.workspace()

    init() {
        workspace.toggleQueue(for: "acme/payments")
    }

    @Test mutating func anAuditIsSavedWithItsFindings() throws {
        var saver = saver()
        recordAudit()
        try saver.save(workspace)
        #expect(disk.history == workspace.history)
        #expect(disk.choices?.queuedRepositoryIDs == [])
        #expect(disk.choices?.repositories.first?.lastAudit != nil)
    }

    @Test mutating func aRepositoryDoesNotLookAuditedWhenItsFindingsAreLost() throws {
        var saver = saver()
        recordAudit()
        disk.isFull = true
        #expect(throws: (any Error).self) { try saver.save(workspace) }
        workspace.updateRepository(id: "acme/tracker") { $0.isPriority = true }
        #expect(throws: (any Error).self) { try saver.save(workspace) }
        #expect(disk.choices == nil)
    }

    @Test mutating func whatWasNotSavedIsSavedTheNextTime() throws {
        var saver = saver()
        recordAudit()
        disk.isFull = true
        try? saver.save(workspace)
        disk.isFull = false
        try saver.save(workspace)
        #expect(disk.history == workspace.history)
        #expect(disk.choices == workspace.choices)
    }

    @Test mutating func onlyWhatChangedIsSaved() throws {
        var saver = saver()
        try saver.save(workspace)
        #expect(disk.choices == nil)
        workspace.updateRepository(id: "acme/tracker") { $0.isPriority = true }
        try saver.save(workspace)
        #expect(disk.choices == workspace.choices)
        #expect(disk.history == nil)
    }

    private func saver() -> WorkspaceSaver {
        WorkspaceSaver(saved: workspace, historyStore: disk) { [disk] in disk.choices = $0 }
    }

    private mutating func recordAudit() {
        let request = workspace.auditRequest(
            for: "acme/payments", agentID: "Claude Code", tuning: AgentTuning(), language: "English"
        )
        let answer = AgentAnswer(report: AuditReport(summary: "summary", findings: []), model: nil)
        workspace.record(AuditOutcome(commit: "abc123", answer: answer), of: request, at: .now)
    }
}

private final class StubDisk: AuditHistoryStore {
    private struct Content {
        var history: AuditHistory?
        var choices: RepositoryChoices?
        var isFull = false
    }

    private let content = Mutex(Content())

    var history: AuditHistory? { content.withLock { $0.history } }
    var choices: RepositoryChoices? {
        get { content.withLock { $0.choices } }
        set { content.withLock { $0.choices = newValue } }
    }
    var isFull: Bool {
        get { content.withLock { $0.isFull } }
        set { content.withLock { $0.isFull = newValue } }
    }

    func load() -> AuditHistory { history ?? AuditHistory() }

    func save(_ history: AuditHistory) throws {
        try content.withLock { content in
            guard !content.isFull else { throw CocoaError(.fileWriteOutOfSpace) }
            content.history = history
        }
    }
}
