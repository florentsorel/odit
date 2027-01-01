/// What an agent changed for remarks, before it is pushed to the pull request.
public struct ReviewFix: Codable, Equatable, Sendable {
    public let threadIDs: [ReviewThread.ID]
    public let title: String?
    public let summary: String
    public let agentID: Agent.ID
    public let model: String?

    public init(threadIDs: [ReviewThread.ID], title: String?, summary: String, agentID: Agent.ID, model: String?) {
        self.threadIDs = threadIDs
        self.title = title
        self.summary = summary
        self.agentID = agentID
        self.model = model
    }
}
