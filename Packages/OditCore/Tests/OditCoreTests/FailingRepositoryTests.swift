import Foundation
@testable import OditCore
import Testing

struct FailingRepositoryTests {
    private static let day: TimeInterval = 86400
    /// 15 January 2027 at 00:00 UTC.
    private let start = Date(timeIntervalSince1970: 1_799_971_200)
    private var workspace = Workspace(
        organizations: [Organization(id: "acme")],
        repositories: [
            Repository(organizationID: "acme", name: "broken", isPriority: true),
            Repository(organizationID: "acme", name: "a"),
            Repository(organizationID: "acme", name: "b"),
        ],
        findings: []
    )

    @Test(arguments: [
        (AuditMode.automatic, false, 1.0, 2),
        (.automatic, true, 1, 2),
        (.manual, true, 1, 2),
        (.automatic, false, 3, 4),
        (.manual, true, 3, 2),
    ])
    mutating func aBrokenRepositoryDoesNotTakeTheAuditsOfTheOthers(
        mode: AuditMode, isQueued: Bool, days: Double, expected: Int
    ) {
        workspace.updateRepository(id: "acme/broken") { $0.mode = mode }
        if isQueued { workspace.toggleQueue(for: "acme/broken") }
        let starts = simulate(days: days)
        #expect(starts["acme/broken"] == expected)
        #expect(starts.values.reduce(0, +) == Int(days * 12))
        #expect(workspace.queuedRepositories.isEmpty)
        #expect(workspace.failedAudits.count == expected)
    }

    @Test mutating func itIsSkippedForADayAfterItsSecondFailure() {
        fail("acme/broken", at: start)
        #expect(workspace.skippedUntil("acme/broken", at: start) == nil)
        fail("acme/broken", at: start.addingTimeInterval(60))
        let end = start.addingTimeInterval(60 + Self.day)
        #expect(workspace.skippedUntil("acme/broken", at: start.addingTimeInterval(60)) == end)
        #expect(!drawn(at: end.addingTimeInterval(-1)).contains("acme/broken"))
        #expect(drawn(at: end).contains("acme/broken"))
        #expect(workspace.skippedUntil("acme/broken", at: end) == nil)
    }

    @Test mutating func aSuccessBringsItBack() {
        fail("acme/broken", at: start)
        fail("acme/broken", at: start.addingTimeInterval(1))
        succeed("acme/broken", at: start.addingTimeInterval(2))
        #expect(drawn(at: start.addingTimeInterval(3)).contains("acme/broken"))
        fail("acme/broken", at: start.addingTimeInterval(3))
        #expect(drawn(at: start.addingTimeInterval(4)).contains("acme/broken"))
    }

    @Test mutating func aRepositoryInTheQueueOrOnRequestIsNotSkipped() {
        fail("acme/broken", at: start)
        fail("acme/broken", at: start)
        workspace.toggleQueue(for: "acme/broken")
        #expect(workspace.skippedUntil("acme/broken", at: start) == nil)
        workspace.toggleQueue(for: "acme/broken")
        workspace.updateRepository(id: "acme/broken") { $0.mode = .manual }
        #expect(workspace.skippedUntil("acme/broken", at: start) == nil)
    }

    @Test mutating func nothingIsSkippedWhenEverythingFails() {
        for id in ["acme/broken", "acme/a", "acme/b"] {
            fail(id, at: start)
            fail(id, at: start)
        }
        #expect(drawn(at: start).count == 3)
        #expect(workspace.skippedUntil("acme/broken", at: start) == nil)
    }

    @Test mutating func aFailureInTheFutureIsIgnored() {
        fail("acme/broken", at: start.addingTimeInterval(365 * Self.day))
        fail("acme/broken", at: start.addingTimeInterval(365 * Self.day))
        #expect(drawn(at: start).contains("acme/broken"))
    }

    /// One audit an hour and 12 a day. Every audit of the broken repository fails.
    private mutating func simulate(days: Double) -> [Repository.ID: Int] {
        var generator = SeededGenerator()
        var pace = AuditPace()
        var starts: [Repository.ID: Int] = [:]
        var date = start
        while date < start.addingTimeInterval(days * Self.day) {
            let status = conditions(pace).status(at: date, lastChange: .distantPast, calendar: .utc)
            guard status.startsAudit(at: date) else {
                date = status.nextDate ?? .distantFuture
                continue
            }
            guard let id = workspace.nextRepository(after: pace.lastRepositoryID, at: date, using: &generator)?.id else { break }
            starts[id, default: 0] += 1
            pace.start(id, isAutomatic: true, at: date)
            if id == "acme/broken" {
                pace.fail(with: .unreadableReport, isAutomatic: true, at: date)
                fail(id, at: date)
            } else {
                pace.succeed()
                succeed(id, at: date)
            }
        }
        return starts
    }

    private func conditions(_ pace: AuditPace) -> AuditConditions {
        AuditConditions(
            gitHubSignIn: .signedIn(login: "octocat", method: .browser), isSetUp: true, canAgentAudit: true,
            isAgentInstalled: true, hasRepository: workspace.hasNextRepository, isAuditing: false, isFixing: false,
            isPaused: false, isLowPowerModeEnabled: false, schedule: Schedule(frequency: .hourly, dailyLimit: 12), pace: pace
        )
    }

    private func drawn(at date: Date) -> [Repository.ID] {
        workspace.drawnRepositories(at: date).map(\.id)
    }

    private mutating func fail(_ id: Repository.ID, at date: Date) {
        workspace.recordFailure(.unreadableReport, of: request(id), at: date)
    }

    private mutating func succeed(_ id: Repository.ID, at date: Date) {
        let answer = AgentAnswer(report: AuditReport(summary: "summary", findings: []), model: nil)
        workspace.record(AuditOutcome(commit: "abc123", answer: answer), of: request(id), at: date)
    }

    private func request(_ id: Repository.ID) -> AuditRequest {
        AuditRequest(repositoryID: id, agentID: "Claude Code")
    }
}
