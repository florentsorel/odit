import Foundation

/// A fix that an agent wrote on this Mac and that nobody has reviewed yet.
public struct LocalFix: Codable, Equatable, Sendable {
    public let branch: String
    public let baseCommit: String
    public let summary: String
    public let agentID: Agent.ID
    public let model: String?
    public let date: Date

    public init(
        branch: String,
        baseCommit: String,
        summary: String,
        agentID: Agent.ID,
        model: String?,
        date: Date
    ) {
        self.branch = branch
        self.baseCommit = baseCommit
        self.summary = summary
        self.agentID = agentID
        self.model = model
        self.date = date
    }
}
