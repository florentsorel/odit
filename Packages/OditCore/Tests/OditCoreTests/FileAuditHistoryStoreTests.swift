import Foundation
import OditCore
import Testing

struct FileAuditHistoryStoreTests {
    private let folder = FileManager.default.temporaryDirectory.appending(path: "odit-tests-\(UUID().uuidString)")
    private var file: URL { folder.appending(path: "history.json") }
    private var store: FileAuditHistoryStore { FileAuditHistoryStore(file: file) }

    @Test func nothingIsSavedAtFirst() throws {
        #expect(try store.load() == AuditHistory())
    }

    @Test func whatIsSavedComesBack() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        var finding = Fixtures.finding()
        try finding.apply(.reject, reason: "On purpose")
        let history = AuditHistory(findings: [finding])
        try store.save(history)
        #expect(try store.load() == history)
    }

    @Test(arguments: [
        AuditError.timeLimitReached(.audit), .agentFailed(details: "no"), .usageLimitReached(until: .distantFuture),
        .gitHub(.rateLimited(until: nil)),
    ])
    func aFailureComesBack(error: AuditError) throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        let history = history(failingWith: error)
        try store.save(history)
        #expect(try store.load() == history)
    }

    @Test func aHistoryWithoutFailuresCanBeRead() throws {
        let history = try JSONDecoder().decode(AuditHistory.self, from: Data(#"{"findings":[],"audits":[]}"#.utf8))
        #expect(history.failedAudits.isEmpty)
    }

    @Test func anUnknownReasonDoesNotLoseTheHistory() throws {
        let data = try JSONEncoder().encode(history(failingWith: .unreadableReport))
        let text = String(decoding: data, as: UTF8.self).replacingOccurrences(of: "unreadableReport", with: "later")
        let history = try JSONDecoder().decode(AuditHistory.self, from: Data(text.utf8))
        #expect(history.failedAudits.map(\.error) == [.unexpected])
    }

    private func history(failingWith error: AuditError) -> AuditHistory {
        var workspace = Fixtures.workspace()
        let request = AuditRequest(repositoryID: "acme/payments", agentID: "Claude Code")
        workspace.recordFailure(error, of: request, at: Date(timeIntervalSince1970: 1_800_000_000))
        return workspace.history
    }

    @Test func onlyThePersonCanReadTheFile() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        try store.save(AuditHistory())
        let attributes = try FileManager.default.attributesOfItem(atPath: file.path())
        #expect(attributes[.posixPermissions] as? Int == 0o600)
    }

    @Test func anUnreadableFileIsKeptAside() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("broken".utf8).write(to: file)
        #expect(throws: (any Error).self) { try store.load() }
        try store.save(AuditHistory())
        #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path()).count == 2)
    }
}
