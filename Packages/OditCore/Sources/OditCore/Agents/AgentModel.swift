public struct AgentModel: Identifiable, Equatable, Sendable {
    public let id: String
    public let name: String
    /// Only for a name that the agent moves to each new version, such as `opus`.
    public let currentVersion: String?
    public let efforts: [AgentEffort]

    public init(id: String, name: String, currentVersion: String? = nil, efforts: [AgentEffort] = []) {
        self.id = id
        self.name = name
        self.currentVersion = currentVersion
        self.efforts = efforts
    }

    public var fullName: String {
        [name, currentVersion].compactMap(\.self).joined(separator: " ")
    }
}
