import Foundation

/// Everything that decides whether Odit starts an audit by itself, and when.
public struct AuditConditions: Equatable, Sendable {
    /// Nothing starts right after a launch, a wake or a change: the person may still be choosing.
    static let calmPeriod: TimeInterval = 60

    public var gitHubSignIn: GitHubSignIn
    public var isSetUp: Bool
    public var canAgentAudit: Bool
    public var isAgentInstalled: Bool
    public var hasRepository: Bool
    public var isAuditing: Bool
    public var isFixing: Bool
    public var isPaused: Bool
    public var isLowPowerModeEnabled: Bool
    public var schedule: Schedule
    public var pace: AuditPace

    public init(
        gitHubSignIn: GitHubSignIn,
        isSetUp: Bool,
        canAgentAudit: Bool,
        isAgentInstalled: Bool,
        hasRepository: Bool,
        isAuditing: Bool,
        isFixing: Bool,
        isPaused: Bool,
        isLowPowerModeEnabled: Bool,
        schedule: Schedule,
        pace: AuditPace
    ) {
        self.gitHubSignIn = gitHubSignIn
        self.isSetUp = isSetUp
        self.canAgentAudit = canAgentAudit
        self.isAgentInstalled = isAgentInstalled
        self.hasRepository = hasRepository
        self.isAuditing = isAuditing
        self.isFixing = isFixing
        self.isPaused = isPaused
        self.isLowPowerModeEnabled = isLowPowerModeEnabled
        self.schedule = schedule
        self.pace = pace
    }

    /// `lastChange` is the last launch, wake or change of these conditions. One in the future comes from a clock that was
    /// wrong.
    public func status(at date: Date, lastChange: Date, calendar: Calendar = .current) -> AuditStatus {
        if let obstacle { return obstacle }
        guard let interval = schedule.frequency.interval else { return .onlyOnRequest }
        let due = pace.dueDate(every: interval, at: date)
        let start = lastChange <= date ? max(due, lastChange.addingTimeInterval(Self.calmPeriod)) : due
        if isDailyLimitReached(at: date, in: calendar), calendar.isDate(max(start, date), inSameDayAs: date) {
            return .dailyLimitReached(until: Self.nextDay(after: date, in: calendar))
        }
        if isFixing, due <= date { return .waitingForFix }
        return .planned(start, after: pace.setback(at: date))
    }

    /// An audit in progress wins over the pause: pausing stops the next audits, not the current one.
    private var obstacle: AuditStatus? {
        if gitHubSignIn == .connecting { return .connecting }
        if !gitHubSignIn.isSignedIn { return .disconnected }
        if isAuditing { return .auditing }
        if !isSetUp { return .settingUp }
        if isPaused { return .paused }
        if schedule.frequency == .onlyOnRequest { return .onlyOnRequest }
        if !canAgentAudit { return .agentNotSupported }
        if !isAgentInstalled { return .agentNotFound }
        if !hasRepository { return .noRepository }
        return isLowPowerModeEnabled ? .lowPowerMode : nil
    }

    private func isDailyLimitReached(at date: Date, in calendar: Calendar) -> Bool {
        pace.startCount(onDayOf: date, in: calendar) >= schedule.dailyLimit
    }

    private static func nextDay(after date: Date, in calendar: Calendar) -> Date {
        calendar.dateInterval(of: .day, for: date)?.end ?? date.addingTimeInterval(86400)
    }
}
