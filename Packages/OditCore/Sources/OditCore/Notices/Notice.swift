/// What is worth telling the person while they look elsewhere. Nothing else is.
public enum Notice: Equatable, Sendable {
    case newFindings([Finding], in: Repository.ID)
    case news(FindingNews, of: Finding)
    case auditsStopped(AuditsStop)

    /// A notice replaces the older one with the same identifier: only the last news of a finding counts.
    public var id: String {
        switch self {
        case .newFindings(_, let repositoryID): "findings:\(repositoryID)"
        case .news(_, let finding): "finding:\(finding.id)"
        case .auditsStopped(let reason): reason.noticeID
        }
    }

    public var threadID: String {
        switch self {
        case .newFindings(_, let repositoryID): repositoryID
        case .news(_, let finding): finding.repositoryID
        case .auditsStopped: "audits"
        }
    }

    public var place: NoticePlace {
        switch self {
        case .newFindings(let findings, let repositoryID):
            findings.count == 1 ? .finding(findings[0].id) : .repository(repositoryID)
        case .news(let news, let finding): news.place(of: finding.id)
        case .auditsStopped(.disconnected): .gitHubSettings
        case .auditsStopped(.repeatedFailures(let audit)): .audits(audit.repositoryID)
        }
    }
}
