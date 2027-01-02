public struct AuditHistory: Codable, Equatable, Sendable {
    public var findings: [Finding]
    public var audits: [AuditRecord]
    /// Missing from the files of the versions that kept no trace of them.
    private var failures: [FailedAudit]?

    public var failedAudits: [FailedAudit] {
        failures ?? []
    }

    public init(findings: [Finding] = [], audits: [AuditRecord] = [], failedAudits: [FailedAudit] = []) {
        self.findings = findings
        self.audits = audits
        self.failures = failedAudits
    }
}
