public struct Organization: Identifiable, Codable, Equatable, Sendable {
    public let id: String

    public init(id: String) {
        self.id = id
    }
}
