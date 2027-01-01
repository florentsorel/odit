import Foundation

public struct AuditRecord: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let repositoryID: Repository.ID
    public let date: Date
    public let commit: String
    public let agentID: Agent.ID
    public let model: String?
    public let summary: String
    public let findingCount: Int
}
