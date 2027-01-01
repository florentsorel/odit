import Foundation

extension Workspace {
    private static let rememberedSummaries = 5

    public var history: AuditHistory {
        AuditHistory(findings: findings, audits: audits)
    }

    public func audits(of repositoryID: Repository.ID) -> [AuditRecord] {
        audits.filter { $0.repositoryID == repositoryID }.sorted { $0.date > $1.date }
    }

    public func auditRequest(
        for repositoryID: Repository.ID,
        agentID: Agent.ID,
        tuning: AgentTuning,
        language: String
    ) -> AuditRequest {
        AuditRequest(
            repositoryID: repositoryID,
            agentID: agentID,
            tuning: tuning,
            language: language,
            knownFindings: findings.filter { $0.repositoryID == repositoryID },
            pastSummaries: audits(of: repositoryID).prefix(Self.rememberedSummaries).map(\.summary)
        )
    }

    /// Returns the number of new findings.
    @discardableResult
    public mutating func record(_ outcome: AuditOutcome, of request: AuditRequest, at date: Date) -> Int {
        let newFindings = newFindings(in: outcome, of: request.repositoryID)
        findings += newFindings
        audits.append(AuditRecord(
            id: UUID(),
            repositoryID: request.repositoryID,
            date: date,
            commit: outcome.commit,
            agentID: request.agentID,
            model: outcome.answer.model,
            summary: outcome.answer.report.summary,
            findingCount: newFindings.count
        ))
        queuedRepositoryIDs.removeAll { $0 == request.repositoryID }
        updateRepository(id: request.repositoryID) { $0.lastAudit = date }
        return newFindings.count
    }

    /// A fixed finding can come back: the fix may not have worked. A rejected one cannot.
    private func knownTitles(in repositoryID: Repository.ID) -> Set<String> {
        Set(findings.filter { $0.repositoryID == repositoryID && $0.status != .fixed }.map { $0.title.lowercased() })
    }

    private func newFindings(in outcome: AuditOutcome, of repositoryID: Repository.ID) -> [Finding] {
        let knownTitles = knownTitles(in: repositoryID)
        let firstNumber = (findings.compactMap(\.number).max() ?? 0) + 1
        return outcome.answer.report.findings
            .filter { !knownTitles.contains($0.title.lowercased()) }
            .enumerated()
            .map { offset, reported in
                reported.finding(
                    id: Finding.identifier(number: firstNumber + offset),
                    in: repositoryID,
                    at: outcome.commit
                )
            }
    }
}

extension Finding {
    private static let prefix = "AUD-"

    static func identifier(number: Int) -> String {
        prefix + String(repeating: "0", count: max(4 - "\(number)".count, 0)) + "\(number)"
    }

    var number: Int? {
        id.hasPrefix(Self.prefix) ? Int(id.dropFirst(Self.prefix.count)) : nil
    }
}
