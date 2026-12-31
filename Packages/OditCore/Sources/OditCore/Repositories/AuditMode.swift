public enum AuditMode: String, CaseIterable, Identifiable, Sendable {
    case automatic
    case manual

    public var id: Self { self }
}
