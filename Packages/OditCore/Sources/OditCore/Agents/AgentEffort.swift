public struct AgentEffort: RawRepresentable, Codable, Hashable, Sendable {
    public static let none = AgentEffort(rawValue: "none")
    public static let minimal = AgentEffort(rawValue: "minimal")
    public static let low = AgentEffort(rawValue: "low")
    public static let medium = AgentEffort(rawValue: "medium")
    public static let high = AgentEffort(rawValue: "high")
    public static let veryHigh = AgentEffort(rawValue: "xhigh")
    public static let maximum = AgentEffort(rawValue: "max")

    static let ascending = [none, minimal, low, medium, high, veryHigh, maximum]

    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }
}
