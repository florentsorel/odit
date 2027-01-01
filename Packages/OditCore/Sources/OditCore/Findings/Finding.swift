import Foundation

public struct Finding: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let repositoryID: Repository.ID
    public let category: FindingCategory
    public let severity: Severity
    public let impact: Int
    public let exposure: Int
    public let confidence: Int
    public let effort: Int
    public let proof: String
    public let fix: String
    public let commit: String?
    public let locations: [SourceLocation]
    public internal(set) var status: FindingStatus
    public private(set) var rejectionReason: String
    public internal(set) var localFix: LocalFix?
    public internal(set) var mergedPullRequest: URL?
    public internal(set) var closingDate: Date?
    private var tunings: [Agent.ID: AgentTuning] = [:]

    public init(
        id: String,
        title: String,
        repositoryID: Repository.ID,
        category: FindingCategory,
        severity: Severity,
        impact: Int,
        exposure: Int,
        confidence: Int,
        effort: Int,
        proof: String,
        fix: String,
        commit: String? = nil,
        locations: [SourceLocation] = [],
        status: FindingStatus = .toTriage,
        rejectionReason: String = ""
    ) {
        self.id = id
        self.title = title
        self.repositoryID = repositoryID
        self.category = category
        self.severity = severity
        self.impact = impact
        self.exposure = exposure
        self.confidence = confidence
        self.effort = effort
        self.proof = proof
        self.fix = fix
        self.commit = commit
        self.locations = locations
        self.status = status
        self.rejectionReason = rejectionReason
    }

    public func tuning(of agentID: Agent.ID) -> AgentTuning {
        tunings[agentID] ?? AgentTuning()
    }

    mutating func setTuning(_ tuning: AgentTuning, of agentID: Agent.ID) {
        tunings[agentID] = tuning.isEmpty ? nil : tuning
    }

    /// Adding half the divisor before dividing rounds to the nearest integer instead of truncating.
    public var score: Int {
        let divisor = max(effort, 1)
        return (impact * exposure * confidence + divisor / 2) / divisor
    }

    public static func triageOrder(_ lhs: Finding, _ rhs: Finding) -> Bool {
        let lhsIsCritical = lhs.severity == .critical
        let rhsIsCritical = rhs.severity == .critical
        if lhsIsCritical != rhsIsCritical {
            return lhsIsCritical
        }
        if lhs.score != rhs.score {
            return lhs.score > rhs.score
        }
        return lhs.id < rhs.id
    }

    static func latestClosedFirst(_ lhs: Finding, _ rhs: Finding) -> Bool {
        let lhsDate = lhs.closingDate ?? .distantPast
        let rhsDate = rhs.closingDate ?? .distantPast
        return lhsDate == rhsDate ? lhs.id > rhs.id : lhsDate > rhsDate
    }

    /// The number ends the address of a pull request.
    public var pullRequestNumber: Int? {
        (mergedPullRequest ?? localFix?.pullRequest).flatMap { Int($0.lastPathComponent) }
    }

    public func matches(search text: String) -> Bool {
        let query = text.trimmingCharacters(in: .whitespaces)
        return query.isEmpty || [id, title, repositoryID].contains { $0.localizedStandardContains(query) }
    }

    /// A finding that still has its fix goes back to the review of this fix: from the triage, writing another one would
    /// delete it without asking.
    private var statusOnceReopened: FindingStatus {
        guard let localFix else { return .toTriage }
        return localFix.pullRequest == nil ? .fixReady : .pullRequestCreated
    }

    public mutating func apply(_ action: FindingAction, reason: String = "", at date: Date = .now) throws(FindingActionError) {
        guard status.availableActions.contains(action) else {
            throw .notAvailable
        }
        let trimmedReason = reason.trimmingCharacters(in: .whitespacesAndNewlines)
        if action == .reject && trimmedReason.isEmpty {
            throw .missingReason
        }
        status = action == .reopen ? statusOnceReopened : action.resultingStatus
        closingDate = status.isClosed ? date : nil
        rejectionReason = action == .reject ? trimmedReason : ""
        if action == .discardFix {
            localFix = nil
        }
        if action == .reopen {
            mergedPullRequest = nil
        }
    }
}
