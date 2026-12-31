public enum AuditFrequency: String, CaseIterable, Identifiable, Sendable {
    case every20Minutes
    case hourly
    case every3Hours
    case onlyOnRequest

    public var id: Self { self }
}
