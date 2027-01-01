public struct AgentModel: Identifiable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let efforts: [AgentEffort]

    public init(id: String, name: String, efforts: [AgentEffort] = []) {
        self.id = id
        self.name = name
        self.efforts = efforts
    }
}
