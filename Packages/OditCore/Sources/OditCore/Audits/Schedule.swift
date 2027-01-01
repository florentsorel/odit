public struct Schedule: Codable, Equatable, Sendable {
    public var frequency: AuditFrequency
    public var dailyLimit: Int
    public var keepsRunningInMenuBar: Bool

    public init(
        frequency: AuditFrequency = .hourly,
        dailyLimit: Int = 12,
        keepsRunningInMenuBar: Bool = true
    ) {
        self.frequency = frequency
        self.dailyLimit = dailyLimit
        self.keepsRunningInMenuBar = keepsRunningInMenuBar
    }
}
