import Foundation

/// What Odit remembers of the audits it started, to decide when it starts the next one by itself.
public struct AuditPace: Codable, Equatable, Sendable {
    static let usageLimitPause: TimeInterval = 3600
    /// The limits of the agents last a week at most: a later date is a mistake.
    static let longestUsageLimit: TimeInterval = 8 * 86400
    static let toleratedFailures = 2
    static let slowestPace: TimeInterval = 3 * 3600
    private static let memory: TimeInterval = 2 * 86400

    public private(set) var lastRepositoryID: Repository.ID?
    private var lastAutomaticStart: Date?
    private var starts: [Date]
    private var failureCount = 0
    private var usageLimitEnd: Date?

    /// The audits of a version that did not keep their start count in the limit of the day too.
    public init(audits: [AuditRecord] = []) {
        starts = audits.map(\.date)
    }

    public mutating func start(_ repositoryID: Repository.ID, isAutomatic: Bool, at date: Date) {
        lastRepositoryID = repositoryID
        starts = starts.filter { abs(date.timeIntervalSince($0)) < Self.memory } + [date]
        if isAutomatic {
            lastAutomaticStart = date
        }
    }

    public mutating func succeed() {
        forgetFailures()
    }

    /// A usage limit is not a failure of the audits: they work again once it is over.
    public mutating func fail(with error: AuditError, isAutomatic: Bool, at date: Date) {
        if case .usageLimitReached = error {
            followUsageLimit(in: error, at: date)
        } else if isAutomatic {
            failureCount += 1
        }
    }

    /// The fixes use the same plan as the audits.
    public mutating func followUsageLimit(in error: AuditError, at date: Date) {
        guard case .usageLimitReached(let end) = error else { return }
        let longest = date.addingTimeInterval(Self.longestUsageLimit)
        let known = end.flatMap { $0 > date && $0 < longest ? $0 : nil }
        usageLimitEnd = known ?? date.addingTimeInterval(Self.usageLimitPause)
    }

    /// Another agent has its own limit and its own problems.
    public mutating func forgetFailures() {
        failureCount = 0
        usageLimitEnd = nil
    }

    /// A start in the future comes from a clock that was wrong, and would block the audits until then.
    func dueDate(every interval: TimeInterval, at date: Date) -> Date {
        let planned = lastAutomaticStart.flatMap { start in
            start <= date ? start.addingTimeInterval(slowed(interval)) : nil
        }
        return max(planned ?? .distantPast, usageLimitEnd ?? .distantPast)
    }

    func startCount(onDayOf date: Date, in calendar: Calendar) -> Int {
        starts.count { calendar.isDate($0, inSameDayAs: date) }
    }

    func setback(at date: Date) -> AuditSetback? {
        if let usageLimitEnd, usageLimitEnd > date { return .usageLimit }
        if hasFailedTooOften { return .repeatedFailures }
        return failureCount > 0 ? .failure : nil
    }

    private var hasFailedTooOften: Bool {
        failureCount > Self.toleratedFailures
    }

    private func slowed(_ interval: TimeInterval) -> TimeInterval {
        hasFailedTooOften ? max(interval * 2, Self.slowestPace) : interval
    }
}
