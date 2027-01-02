import Foundation

public struct Workspace: Equatable, Sendable {
    public var organizations: [Organization]
    public var repositories: [Repository]
    public internal(set) var findings: [Finding]
    public internal(set) var audits: [AuditRecord] = []
    public internal(set) var failedAudits: [FailedAudit] = []
    var queuedRepositoryIDs: [Repository.ID] = []
    /// The repositories with choices of the person that GitHub does not show now, for the day they come back.
    var hiddenRepositories: [Repository] = []

    public init(organizations: [Organization], repositories: [Repository], findings: [Finding]) {
        self.organizations = organizations
        self.repositories = repositories
        self.findings = findings
    }

    public init(choices: RepositoryChoices, history: AuditHistory) {
        self.init(organizations: choices.organizations, repositories: choices.repositories, findings: history.findings)
        audits = history.audits
        failedAudits = history.failedAudits
        queuedRepositoryIDs = choices.queuedRepositoryIDs
        hiddenRepositories = choices.hiddenRepositories
    }

    public var auditedRepositories: [Repository] {
        repositories.filter(\.isIncluded)
    }

    public func repository(id: Repository.ID) -> Repository? {
        repositories.first { $0.id == id }
    }

    public mutating func updateRepository(id: Repository.ID, _ change: (inout Repository) -> Void) {
        guard let index = repositories.firstIndex(where: { $0.id == id }) else { return }
        change(&repositories[index])
    }

    public func auditedRepositories(in organizationID: Organization.ID) -> [Repository] {
        auditedRepositories.filter { $0.organizationID == organizationID }
    }

    public func findings(matching filter: FindingFilter, search: String = "") -> [Finding] {
        findings
            .filter { filter.contains($0.status) && $0.matches(search: search) }
            .sorted(by: Finding.triageOrder)
    }

    public func findings(
        in repositoryID: Repository.ID,
        scope: FindingScope = .all,
        search: String = ""
    ) -> [Finding] {
        findings
            .filter { $0.repositoryID == repositoryID && scope.contains($0.status) && $0.matches(search: search) }
            .sorted(by: Finding.triageOrder)
    }

    public func triageCount(in repositoryID: Repository.ID) -> Int {
        findings.count { $0.repositoryID == repositoryID && $0.status == .toTriage }
    }

    public func finding(id: Finding.ID) -> Finding? {
        findings.first { $0.id == id }
    }

    /// Unlike a rejected finding, a deleted one is forgotten: a later audit can report it again.
    public mutating func deleteFindings(ids: Set<Finding.ID>) {
        findings.removeAll { ids.contains($0.id) }
    }

    public mutating func apply(
        _ action: FindingAction,
        reason: String = "",
        toFinding id: Finding.ID,
        at date: Date = .now
    ) throws(FindingActionError) {
        guard let index = findings.firstIndex(where: { $0.id == id }) else {
            throw .findingNotFound
        }
        try findings[index].apply(action, reason: reason, at: date)
    }

    public mutating func setTuning(_ tuning: AgentTuning, of agentID: Agent.ID, forFinding id: Finding.ID) {
        guard let index = findings.firstIndex(where: { $0.id == id }) else { return }
        findings[index].setTuning(tuning, of: agentID)
    }
}
