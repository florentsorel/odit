public enum AuditMode: String, CaseIterable, Codable, Identifiable, Sendable {
    case automatic
    case manual

    public var id: Self { self }
}
