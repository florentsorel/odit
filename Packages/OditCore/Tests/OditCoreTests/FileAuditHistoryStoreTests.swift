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
