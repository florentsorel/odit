public struct Workspace: Equatable, Sendable {
    public var organizations: [Organization]
    public var repositories: [Repository]
    public private(set) var findings: [Finding]
    private(set) var queuedRepositoryIDs: Set<Repository.ID> = []

    public init(organizations: [Organization], repositories: [Repository], findings: [Finding]) {
        self.organizations = organizations
        self.repositories = repositories
        self.findings = findings
    }

    public init(choices: RepositoryChoices, findings: [Finding]) {
        self.init(organizations: choices.organizations, repositories: choices.repositories, findings: findings)
        queuedRepositoryIDs = choices.queuedRepositoryIDs
    }

    public var selectedOrganizations: [Organization] {
        organizations.filter(\.isSelected)
    }

    public var auditedRepositories: [Repository] {
        let selectedIDs = Set(selectedOrganizations.map(\.id))
        return repositories.filter { $0.isIncluded && selectedIDs.contains($0.organizationID) }
    }

    public func repository(id: Repository.ID) -> Repository? {
        repositories.first { $0.id == id }
    }

    public mutating func updateRepository(id: Repository.ID, _ change: (inout Repository) -> Void) {
        guard let index = repositories.firstIndex(where: { $0.id == id }) else { return }
        change(&repositories[index])
    }

    public func repositoryCount(in organizationID: Organization.ID) -> Int {
        repositories.count { $0.organizationID == organizationID }
    }

    public func auditedRepositories(in organizationID: Organization.ID) -> [Repository] {
        auditedRepositories.filter { $0.organizationID == organizationID }
    }

    public func selectableRepositoryIDs(matching search: String) -> Set<Repository.ID> {
        let selectedIDs = Set(selectedOrganizations.map(\.id))
        return Set(
            repositories
                .filter { selectedIDs.contains($0.organizationID) && $0.matches(search: search) }
                .map(\.id)
        )
    }

    public func findings(matching filter: FindingFilter, search: String = "") -> [Finding] {
        findings
            .filter { filter.contains($0.status) && $0.matches(search: search) }
            .sorted(by: Finding.triageOrder)
    }

    public func findings(in repositoryID: Repository.ID, search: String = "") -> [Finding] {
        findings
            .filter { $0.repositoryID == repositoryID && $0.matches(search: search) }
            .sorted(by: Finding.triageOrder)
    }

    public func triageCount(in repositoryID: Repository.ID) -> Int {
        findings.count { $0.repositoryID == repositoryID && $0.status == .toTriage }
    }

    public func finding(id: Finding.ID) -> Finding? {
        findings.first { $0.id == id }
    }

    public mutating func apply(
        _ action: FindingAction,
        reason: String = "",
        toFinding id: Finding.ID
    ) throws(FindingActionError) {
        guard let index = findings.firstIndex(where: { $0.id == id }) else {
            throw .findingNotFound
        }
        try findings[index].apply(action, reason: reason)
    }

    public mutating func setIncluded(_ isIncluded: Bool, for ids: Set<Repository.ID>) {
        for index in repositories.indices where ids.contains(repositories[index].id) {
            repositories[index].isIncluded = isIncluded
        }
    }

    /// The queue is not cleaned when the choices change, so a queued repository counts only while it is audited.
    public func isQueued(_ repositoryID: Repository.ID) -> Bool {
        queuedRepositoryIDs.contains(repositoryID) && auditedRepositories.contains { $0.id == repositoryID }
    }

    public mutating func toggleQueue(for repositoryID: Repository.ID) {
        if isQueued(repositoryID) {
            queuedRepositoryIDs.remove(repositoryID)
        } else if auditedRepositories.contains(where: { $0.id == repositoryID }) {
            queuedRepositoryIDs.insert(repositoryID)
        }
    }
}
