import Foundation
@testable import OditCore
import Testing

struct AuditPaceTests {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private let hour: TimeInterval = 3600
    private var pace = AuditPace()

    @Test func theFirstAuditIsDueAtOnce() {
        #expect(due() == .distantPast)
    }

    @Test mutating func thePaceCountsFromTheStartOfAnAutomaticAudit() {
        pace.start("acme/a", isAutomatic: true, at: start)
        pace.start("acme/b", isAutomatic: false, at: start.addingTimeInterval(600))
        #expect(due() == start.addingTimeInterval(hour))
        #expect(pace.lastRepositoryID == "acme/b")
    }

    @Test mutating func aRelaunchForgetsNothing() throws {
        pace.start("acme/a", isAutomatic: true, at: start)
        pace.fail(with: .unreadableReport, isAutomatic: true, at: start)
        pace.fail(with: .usageLimitReached(until: nil), isAutomatic: true, at: start)
        #expect(try JSONDecoder().decode(AuditPace.self, from: JSONEncoder().encode(pace)) == pace)
    }

    @Test(arguments: [(1, 1.0, AuditSetback.failure), (2, 1, .failure), (3, 3, .repeatedFailures), (9, 3, .repeatedFailures)])
    mutating func severalFailuresSlowThePace(count: Int, hours: Double, expected: AuditSetback) {
        fail(times: count)
        #expect(due() == start.addingTimeInterval(hours * hour))
        #expect(pace.setback(at: start) == expected)
    }

    @Test mutating func theFailureThatSlowsThePaceIsReportedOnce() throws {
        let first = (1...4).map { _ in pace.fail(with: .unreadableReport, isAutomatic: true, at: start) }
        #expect(first == [false, false, true, false])
        pace = try JSONDecoder().decode(AuditPace.self, from: JSONEncoder().encode(pace))
        let afterRelaunch = pace.fail(with: .unreadableReport, isAutomatic: true, at: start)
        #expect(!afterRelaunch)
        pace.succeed()
        let second = (1...3).map { _ in pace.fail(with: .unreadableReport, isAutomatic: true, at: start) }
        #expect(second == [false, false, true])
    }

    @Test mutating func aSlowPaceIsSlowedToo() {
        fail(times: 3)
        #expect(due(every: 3 * hour) == start.addingTimeInterval(6 * hour))
    }

    @Test mutating func aSuccessBringsTheUsualPaceBack() {
        fail(times: 3)
        pace.fail(with: .usageLimitReached(until: nil), isAutomatic: true, at: start)
        pace.succeed()
        #expect(due() == start.addingTimeInterval(hour))
        #expect(pace.setback(at: start) == nil)
    }

    @Test mutating func aFailureOfAnAuditStartedByHandDoesNotSlowTheOthers() {
        for _ in 1...3 {
            pace.fail(with: .unreadableReport, isAutomatic: false, at: start)
        }
        #expect(pace.setback(at: start) == nil)
    }

    @Test(arguments: [
        (nil, 1.0),
        (5.0, 5.0),
        (-1, 1),
        (24 * 365, 1),
    ] as [(Double?, Double)])
    mutating func aUsageLimitIsWaitedFor(end: Double?, expected: Double) {
        pace.start("acme/a", isAutomatic: true, at: start.addingTimeInterval(-hour))
        let error = AuditError.usageLimitReached(until: end.map { start.addingTimeInterval($0 * hour) })
        pace.fail(with: error, isAutomatic: false, at: start)
        #expect(due() == start.addingTimeInterval(expected * hour))
        #expect(pace.setback(at: start) == .usageLimit)
        #expect(pace.setback(at: start.addingTimeInterval(expected * hour)) == nil)
    }

    @Test mutating func aUsageLimitNeverMakesThePaceFaster() {
        pace.start("acme/a", isAutomatic: true, at: start)
        pace.fail(with: .usageLimitReached(until: nil), isAutomatic: true, at: start)
        #expect(due(every: 3 * hour) == start.addingTimeInterval(3 * hour))
    }

    @Test mutating func aFixCanMeetTheUsageLimit() {
        pace.followUsageLimit(in: .nothingChanged(details: ""), at: start)
        #expect(pace.setback(at: start) == nil)
        pace.followUsageLimit(in: .usageLimitReached(until: nil), at: start)
        #expect(pace.setback(at: start) == .usageLimit)
    }

    @Test mutating func anotherAgentStartsAfresh() {
        fail(times: 3)
        pace.fail(with: .usageLimitReached(until: nil), isAutomatic: true, at: start)
        pace.forgetFailures()
        #expect(pace.setback(at: start) == nil)
        #expect(due() == start.addingTimeInterval(hour))
    }

    @Test mutating func aClockThatWasWrongDoesNotBlockTheAudits() {
        pace.start("acme/a", isAutomatic: true, at: start.addingTimeInterval(86400 * 365))
        #expect(due() == .distantPast)
    }

    @Test mutating func aUsageLimitOfAClockThatWasWrongIsIgnored() {
        pace.fail(with: .usageLimitReached(until: nil), isAutomatic: true, at: start.addingTimeInterval(86400 * 365))
        #expect(due() == .distantPast)
        #expect(pace.setback(at: start) == nil)
    }

    @Test mutating func theNextAuditWaitsAfterAStop() {
        pace.start("acme/a", isAutomatic: true, at: start.addingTimeInterval(-3 * hour))
        pace.stop(at: start)
        #expect(due() == start.addingTimeInterval(hour))
        #expect(pace.startCount(onDayOf: start, in: .utc) == 1)
    }

    /// `gh` can fail for a moment, and only GitHub can refuse a sign-in.
    @Test(arguments: [
        (GitHubError.signInExpired, true), (.unauthorized, true), (.commandLineSignedOut, false), (.commandLineNotFound, false),
    ])
    mutating func onlyTheEndOfTheSignInDoesNotSlowThePace(error: GitHubError, endsSignIn: Bool) {
        for _ in 1...3 {
            pace.fail(with: .gitHub(error), isAutomatic: true, at: start)
        }
        #expect(error.endsSignIn == endsSignIn)
        #expect(pace.setback(at: start) == (endsSignIn ? nil : .repeatedFailures))
    }

    @Test mutating func everyStartOfTheDayCounts() {
        let calendar = Calendar.utc
        pace.start("acme/a", isAutomatic: true, at: start)
        pace.start("acme/b", isAutomatic: false, at: start)
        #expect(pace.startCount(onDayOf: start, in: calendar) == 2)
        #expect(pace.startCount(onDayOf: start.addingTimeInterval(86400), in: calendar) == 0)
    }

    private mutating func fail(times count: Int) {
        pace.start("acme/a", isAutomatic: true, at: start)
        for _ in 1...count {
            pace.fail(with: .unreadableReport, isAutomatic: true, at: start)
        }
    }

    private func due(every interval: TimeInterval = 3600) -> Date {
        pace.dueDate(every: interval, at: start)
    }
}

extension Calendar {
    static let utc = calendar(in: "UTC")

    static func calendar(in timeZone: String) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: timeZone)!
        return calendar
    }
}
