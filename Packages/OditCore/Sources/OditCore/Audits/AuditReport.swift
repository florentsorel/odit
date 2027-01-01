public struct AuditReport: Codable, Equatable, Sendable {
    public let summary: String
    public let findings: [ReportedFinding]

    public init(summary: String, findings: [ReportedFinding]) {
        self.summary = summary
        self.findings = findings
    }
}
