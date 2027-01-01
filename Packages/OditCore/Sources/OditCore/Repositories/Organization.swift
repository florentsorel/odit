public struct Organization: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public var isSelected: Bool

    public init(id: String, isSelected: Bool) {
        self.id = id
        self.isSelected = isSelected
    }
}
