import Foundation
@testable import OditCore
import Testing

struct AuditConditionsTests {
    /// 15 January 2027 at 08:00 UTC.
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private let minute: TimeInterval = 60
    private let hour: TimeInterval = 3600
    private var conditions = AuditConditions(
        gitHubSignIn: .signedIn(login: "octocat", method: .browser),
        isSetUp: true,
        canAgentAudit: true,
        isAgentInstalled: true,
        hasRepository: true,
        isAuditing: false,
        isFixing: false,
        isPaused: false,
        isLowPowerModeEnabled: false,
        schedule: Schedule(frequency: .hourly, dailyLimit: 3),
        pace: AuditPace()
    )

    /// From the most blocking one: each obstacle hides the ones after it.
    @Test mutating func theMostBlockingObstacleIsTheOneShown() {
        let obstacles: [(WritableKeyPath<AuditConditions, Bool>, Bool, AuditStatus)] = [
            (\.isLowPowerModeEnabled, true, .lowPowerMode),
            (\.hasRepository, false, .noRepository),
            (\.isAgentInstalled, false, .agentNotFound),
            (\.canAgentAudit, false, .agentNotSupported),
            (\.schedule.isOnlyOnRequest, true, .onlyOnRequest),
            (\.isPaused, true, .paused),
            (\.isSetUp, false, .settingUp),
            (\.isAuditing, true, .auditing),
        ]
        for (keyPath, value, expected) in obstacles {
            conditions[keyPath: keyPath] = value
            #expect(status() == expected)
            #expect(status().nextDate == nil)
            #expect(!status().startsAudit(at: now))
        }
        conditions.gitHubSignIn = .connecting
        #expect(status() == .connecting)
        for signIn in [GitHubSignIn.signedOut, .showingCode(Fixtures.deviceCode), .waitingForApproval(Fixtures.deviceCode)] {
            conditions.gitHubSignIn = signIn
            #expect(status() == .disconnected)
        }
    }

    @Test func theFirstAuditStartsAShortMomentAfterTheLaunch() {
        let first = now.addingTimeInterval(minute)
        #expect(status(lastChange: now) == .planned(first, after: nil))
        #expect(!status(lastChange: now).startsAudit(at: now))
        #expect(status(at: first, lastChange: now).startsAudit(at: first))
    }

    @Test(arguments: [
        (AuditFrequency.every20Minutes, 20.0),
        (.hourly, 60),
        (.every3Hours, 180),
    ])
    mutating func theNextAuditFollowsThePace(frequency: AuditFrequency, minutes: Double) {
        conditions.schedule.frequency = frequency
        startAudit(at: now)
        let next = now.addingTimeInterval(minutes * minute)
        #expect(status() == .planned(next, after: nil))
        #expect(!status(at: next.addingTimeInterval(-1)).startsAudit(at: next.addingTimeInterval(-1)))
        #expect(status(at: next).startsAudit(at: next))
    }

    @Test mutating func aRelaunchBeforeTheTimeChangesNothing() {
        startAudit(at: now)
        let launch = now.addingTimeInterval(30 * minute)
        #expect(status(at: launch, lastChange: launch) == .planned(now.addingTimeInterval(hour), after: nil))
    }

    @Test mutating func aClockPutBackDoesNotDelayTheNextAudit() {
        startAudit(at: now)
        #expect(status(lastChange: now.addingTimeInterval(24 * hour)) == .planned(now.addingTimeInterval(hour), after: nil))
    }

    @Test mutating func aNightAsleepIsCaughtUpWithOneAudit() {
        startAudit(at: now)
        let wake = now.addingTimeInterval(9 * hour)
        let next = wake.addingTimeInterval(minute)
        #expect(status(at: wake, lastChange: wake) == .planned(next, after: nil))
        startAudit(at: next)
        #expect(status(at: next, lastChange: next) == .planned(next.addingTimeInterval(hour), after: nil))
    }

    @Test mutating func aFixDelaysOnlyAnAuditThatIsDue() {
        startAudit(at: now)
        conditions.isFixing = true
        #expect(status() == .planned(now.addingTimeInterval(hour), after: nil))
        let due = now.addingTimeInterval(hour)
        #expect(status(at: due) == .waitingForFix)
        conditions.isFixing = false
        #expect(status(at: due, lastChange: due) == .planned(due.addingTimeInterval(minute), after: nil))
    }

    @Test(arguments: [true, false])
    mutating func theLimitOfTheDayCountsEveryAudit(isAutomatic: Bool) {
        for _ in 1...3 {
            conditions.pace.start("acme/a", isAutomatic: isAutomatic, at: now)
        }
        let midnight = now.addingTimeInterval(16 * hour)
        let later = now.addingTimeInterval(2 * hour)
        #expect(status(at: later) == .dailyLimitReached(until: midnight))
        #expect(!status(at: later).startsAudit(at: midnight))
        #expect(status(at: midnight).startsAudit(at: midnight))
    }

    @Test mutating func thePaceStillHoldsAfterMidnight() {
        let evening = now.addingTimeInterval(15.5 * hour)
        for _ in 1...3 {
            startAudit(at: evening)
        }
        #expect(status(at: evening) == .planned(evening.addingTimeInterval(hour), after: nil))
    }

    @Test mutating func aHigherLimitLetsTheAuditsGoOn() {
        for _ in 1...3 {
            conditions.pace.start("acme/a", isAutomatic: false, at: now)
        }
        conditions.schedule.dailyLimit = 4
        #expect(status().startsAudit(at: now))
    }

    /// In Paris this day has 23 hours, and it starts at 23:00 UTC.
    @Test mutating func theDayIsTheOneOfTheCalendar() {
        let paris = Calendar.calendar(in: "Europe/Paris")
        let day = DateComponents(calendar: paris, year: 2027, month: 3, day: 28, hour: 1).date!
        for _ in 1...3 {
            startAudit(at: day)
        }
        let later = day.addingTimeInterval(5 * hour)
        let status = conditions.status(at: later, lastChange: .distantPast, calendar: paris)
        #expect(status == .dailyLimitReached(until: day.addingTimeInterval(22 * hour)))
    }

    @Test mutating func theReasonOfADelayIsGiven() {
        startAudit(at: now)
        conditions.pace.fail(with: .unreadableReport, isAutomatic: true, at: now)
        #expect(status() == .planned(now.addingTimeInterval(hour), after: .failure))
        conditions.pace.fail(with: .usageLimitReached(until: now.addingTimeInterval(4 * hour)), isAutomatic: true, at: now)
        #expect(status() == .planned(now.addingTimeInterval(4 * hour), after: .usageLimit))
    }

    private mutating func startAudit(at date: Date) {
        conditions.pace.start("acme/a", isAutomatic: true, at: date)
    }

    private func status(at date: Date? = nil, lastChange: Date = .distantPast) -> AuditStatus {
        conditions.status(at: date ?? now, lastChange: lastChange, calendar: .utc)
    }
}

extension Schedule {
    fileprivate var isOnlyOnRequest: Bool {
        get { frequency == .onlyOnRequest }
        set { frequency = newValue ? .onlyOnRequest : .hourly }
    }
}
