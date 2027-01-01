public struct AuditHistory: Codable, Equatable, Sendable {
    public var findings: [Finding]
    public var audits: [AuditRecord]

    public init(findings: [Finding] = [], audits: [AuditRecord] = []) {
        self.findings = findings
        self.audits = audits
    }
}
