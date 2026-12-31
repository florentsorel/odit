public struct Schedule: Equatable, Sendable {
    public var frequency: AuditFrequency
    public var dailyLimit: Int
    public var keepsRunningInMenuBar: Bool
    public var opensAtLogin: Bool

    public init(
        frequency: AuditFrequency = .hourly,
        dailyLimit: Int = 12,
        keepsRunningInMenuBar: Bool = true,
        opensAtLogin: Bool = false
    ) {
        self.frequency = frequency
        self.dailyLimit = dailyLimit
        self.keepsRunningInMenuBar = keepsRunningInMenuBar
        self.opensAtLogin = opensAtLogin
    }
}
