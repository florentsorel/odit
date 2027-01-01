public struct ReportedFinding: Codable, Equatable, Sendable {
    public let title: String
    public let category: FindingCategory
    public let severity: Severity
    public let impact: Int
    public let exposure: Int
    public let confidence: Int
    public let effort: Int
    public let proof: String
    public let fix: String
    public var locations: [SourceLocation]

    public init(
        title: String,
        category: FindingCategory,
        severity: Severity,
        impact: Int,
        exposure: Int,
        confidence: Int,
        effort: Int,
        proof: String,
        fix: String,
        locations: [SourceLocation]
    ) {
        self.title = title
        self.category = category
        self.severity = severity
        self.impact = impact
        self.exposure = exposure
        self.confidence = confidence
        self.effort = effort
        self.proof = proof
        self.fix = fix
        self.locations = locations
    }

    func finding(id: Finding.ID, in repositoryID: Repository.ID, at commit: String) -> Finding {
        Finding(
            id: id,
            title: title,
            repositoryID: repositoryID,
            category: category,
            severity: severity,
            impact: Self.score(impact),
            exposure: Self.score(exposure),
            confidence: Self.score(confidence),
            effort: Self.score(effort),
            proof: proof,
            fix: fix,
            commit: commit,
            locations: locations
        )
    }

    private static func score(_ value: Int) -> Int {
        min(max(value, 1), 5)
    }
}
