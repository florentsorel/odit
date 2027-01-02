import Foundation

/// The trace of an audit that gave no report. Nobody may have been there to see it fail.
public struct FailedAudit: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let repositoryID: Repository.ID
    public let date: Date
    public let agentID: Agent.ID
    public let error: AuditError

    init(repositoryID: Repository.ID, date: Date, agentID: Agent.ID, error: AuditError) {
        id = UUID()
        self.repositoryID = repositoryID
        self.date = date
        self.agentID = agentID
        self.error = error
    }

    /// A reason that this version does not know must not make the whole history unreadable.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        repositoryID = try container.decode(Repository.ID.self, forKey: .repositoryID)
        date = try container.decode(Date.self, forKey: .date)
        agentID = try container.decode(Agent.ID.self, forKey: .agentID)
        error = (try? container.decode(AuditError.self, forKey: .error)) ?? .unexpected
    }
}
