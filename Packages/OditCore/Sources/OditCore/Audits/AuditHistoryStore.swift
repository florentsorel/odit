public protocol AuditHistoryStore: Sendable {
    func load() throws -> AuditHistory
    func save(_ history: AuditHistory) throws
}
