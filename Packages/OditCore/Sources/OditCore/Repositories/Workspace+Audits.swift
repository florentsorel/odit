import Foundation

extension Workspace {
    private static let rememberedSummaries = 5

    public var history: AuditHistory {
        AuditHistory(findings: findings, audits: audits, failedAudits: failedAudits)
    }

    public func audits(of repositoryID: Repository.ID) -> [AuditRecord] {
        audits.filter { $0.repositoryID == repositoryID }.sorted { $0.date > $1.date }
    }

    public func pastAudits(of repositoryID: Repository.ID) -> [PastAudit] {
        let finished = audits.filter { $0.repositoryID == repositoryID }.map(PastAudit.finished)
        let failed = failedAudits.filter { $0.repositoryID == repositoryID }.map(PastAudit.failed)
        return (finished + failed).sorted { $0.date > $1.date }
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

    public mutating func recordFailure(_ error: AuditError, of request: AuditRequest, at date: Date) {
        failedAudits.append(FailedAudit(
            repositoryID: request.repositoryID,
            date: date,
            agentID: request.agentID,
            error: error
        ))
        if error.canComeFromRepository {
            updateQueue(afterFailureOf: request.repositoryID, keepsPlace: error.isLostConnection, at: date)
        }
    }

    /// A repository that fails goes to the end of the queue, where it does not block the others, and leaves it when it
    /// keeps failing.
    private mutating func updateQueue(afterFailureOf repositoryID: Repository.ID, keepsPlace: Bool, at date: Date) {
        guard let index = queuedRepositoryIDs.firstIndex(of: repositoryID) else { return }
        if keepsFailing(repositoryID, at: date) {
            queuedRepositoryIDs.remove(at: index)
        } else if !keepsPlace {
            queuedRepositoryIDs.append(queuedRepositoryIDs.remove(at: index))
        }
    }

    private func newFindings(in outcome: AuditOutcome, of repositoryID: Repository.ID) -> [Finding] {
        let knownFindings = findings.filter { $0.repositoryID == repositoryID }
        let firstNumber = (findings.compactMap(\.number).max() ?? 0) + 1
        return outcome.answer.report.findings
            .filter { !$0.repeats(anyOf: knownFindings) }
            .withoutRepeats()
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
