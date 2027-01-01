import Foundation

public struct FileAuditHistoryStore: AuditHistoryStore {
    private let file: URL

    public init(file: URL) {
        self.file = file
    }

    /// A file that cannot be read is kept under another name: the next save would otherwise erase it.
    public func load() throws -> AuditHistory {
        guard FileManager.default.fileExists(atPath: file.path(percentEncoded: false)) else { return AuditHistory() }
        do {
            return try JSONDecoder().decode(AuditHistory.self, from: Data(contentsOf: file))
        } catch {
            try FileManager.default.moveItem(at: file, to: file.appendingPathExtension("unreadable-\(UUID().uuidString)"))
            throw error
        }
    }

    public func save(_ history: AuditHistory) throws {
        try FileManager.default.createDirectory(
            at: file.deletingLastPathComponent(),
            withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700]
        )
        try JSONEncoder().encode(history).write(to: file, options: .atomic)
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: file.path(percentEncoded: false))
    }
}
