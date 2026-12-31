public struct Agent: Identifiable, Equatable, Sendable {
    public let id: String
    public let isInstalled: Bool

    public init(id: String, isInstalled: Bool) {
        self.id = id
        self.isInstalled = isInstalled
    }
}
