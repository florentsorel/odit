import Foundation

public struct Repository: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let organizationID: Organization.ID
    public let name: String
    public var isIncluded: Bool
    public var mode: AuditMode
    public var isPriority: Bool
    public var lastAudit: Date?
    public private(set) var lastPush: Date?
    private var tunings: [Agent.ID: AgentTuning]?
    private var privacy: Bool?

    public var isPrivate: Bool {
        privacy ?? false
    }

    var hasChoices: Bool {
        isIncluded || mode != .automatic || isPriority || tunings != nil
    }

    public init(
        organizationID: Organization.ID,
        name: String,
        isIncluded: Bool = true,
        mode: AuditMode = .automatic,
        isPriority: Bool = false,
        lastAudit: Date? = nil
    ) {
        self.id = "\(organizationID)/\(name)"
        self.organizationID = organizationID
        self.name = name
        self.isIncluded = isIncluded
        self.mode = mode
        self.isPriority = isPriority
        self.lastAudit = lastAudit
    }

    func updated(from entry: GitHubCatalog.Entry) -> Repository {
        var repository = self
        repository.privacy = entry.isPrivate
        repository.lastPush = entry.lastPush
        return repository
    }

    public func matches(search text: String) -> Bool {
        let query = text.trimmingCharacters(in: .whitespaces)
        return query.isEmpty || name.localizedStandardContains(query)
    }

    public func tuning(of agentID: Agent.ID) -> AgentTuning {
        tunings?[agentID] ?? AgentTuning()
    }

    public mutating func setTuning(_ tuning: AgentTuning, of agentID: Agent.ID) {
        var newTunings = tunings ?? [:]
        newTunings[agentID] = tuning.isEmpty ? nil : tuning
        tunings = newTunings.isEmpty ? nil : newTunings
    }
}
