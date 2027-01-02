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
            Repository(organizationID: "acme", name: "c"),
            Repository(organizationID: "acme", name: "d"),
        ],
        findings: []
    )

    private static let broken = AuditError.unreadableReport
    private static let lost = AuditError.agentFailed(details: "Connection closed mid-response")

    @Test(arguments: [broken, lost], [
        (AuditMode.automatic, false, 1.0, 2),
        (.automatic, true, 1, 2),
        (.manual, true, 1, 2),
        (.automatic, false, 3, 4),
        (.manual, true, 3, 2),
    ])
    mutating func aBrokenRepositoryDoesNotTakeTheAuditsOfTheOthers(
        error: AuditError, example: (mode: AuditMode, isQueued: Bool, days: Double, expected: Int)
    ) {
        workspace.updateRepository(id: "acme/broken") { $0.mode = example.mode }
        if example.isQueued { workspace.toggleQueue(for: "acme/broken") }
        let starts = simulate(days: example.days) { id, _ in id == "acme/broken" ? error : nil }
        #expect(starts["acme/broken"] == example.expected)
        #expect(starts.values.reduce(0, +) == Int(example.days * 12))
        #expect(workspace.queuedRepositories.isEmpty)
    }

    @Test(arguments: [broken, lost])
    mutating func twoBrokenRepositoriesDoNotBlockTheQueue(error: AuditError) {
        for id in ["acme/broken", "acme/a", "acme/c"] {
            workspace.toggleQueue(for: id)
        }
        let starts = simulate(days: 1) { id, _ in ["acme/broken", "acme/a"].contains(id) ? error : nil }
        #expect(starts["acme/broken"] == 2)
        #expect(starts["acme/a"] == 2)
        #expect(starts["acme/c", default: 0] >= 1)
        #expect(workspace.queuedRepositories.isEmpty)
    }

    /// The only healthy repositories are not in the queue.
    @Test(arguments: [broken, lost])
    mutating func aQueueOfBrokenRepositoriesLeavesRoomForTheDraw(error: AuditError) {
        workspace.toggleQueue(for: "acme/broken")
        workspace.toggleQueue(for: "acme/a")
        let starts = simulate(days: 1) { id, _ in ["acme/broken", "acme/a"].contains(id) ? error : nil }
        #expect(starts["acme/broken"] == 2)
        #expect(starts["acme/a"] == 2)
        #expect(workspace.queuedRepositories.isEmpty)
    }

    @Test(arguments: [broken, lost], [12.0, 24])
    mutating func anOutageIsNotHeldAgainstTheRepositories(error: AuditError, hours: Double) {
        let outage = start.addingTimeInterval(6 * 3600)
        let end = outage.addingTimeInterval(hours * 3600)
        _ = simulate(days: 3) { _, date in date >= outage && date < end ? error : nil }
        #expect(!workspace.failedAudits.isEmpty)
        #expect(workspace.failedAudits.allSatisfy { workspace.skippedUntil($0.repositoryID, at: end) == nil })
        #expect(Set(workspace.audits.filter { $0.date >= end }.map(\.repositoryID)).count == 5)
    }

    @Test mutating func aQueueSurvivesALostConnection() {
        workspace.toggleQueue(for: "acme/a")
        workspace.toggleQueue(for: "acme/c")
        let end = start.addingTimeInterval(12 * 3600)
        _ = simulate(days: 0.5) { _, _ in Self.lost }
        #expect(workspace.queuedRepositories.map(\.id) == ["acme/a", "acme/c"])
        #expect(workspace.failedAudits.count > 2)
        #expect(drawn(at: end).count == 5)
    }

    @Test mutating func itIsSkippedForADayOnceItFailsWhileOthersWork() {
        fail("acme/broken", at: start)
        fail("acme/broken", at: start.addingTimeInterval(20))
        #expect(workspace.skippedUntil("acme/broken", at: start.addingTimeInterval(20)) == nil)
        succeed("acme/a", at: start.addingTimeInterval(40))
        fail("acme/broken", at: start.addingTimeInterval(60))
        let end = start.addingTimeInterval(60 + Self.day)
        #expect(workspace.skippedUntil("acme/broken", at: start.addingTimeInterval(60)) == end)
        #expect(!drawn(at: end.addingTimeInterval(-1)).contains("acme/broken"))
        #expect(drawn(at: end).contains("acme/broken"))
        #expect(workspace.skippedUntil("acme/broken", at: end) == nil)
    }

    @Test mutating func aSuccessBringsItBack() {
        breakRepository()
        #expect(!drawn(at: start.addingTimeInterval(3)).contains("acme/broken"))
        succeed("acme/broken", at: start.addingTimeInterval(4))
        fail("acme/broken", at: start.addingTimeInterval(5))
        #expect(drawn(at: start.addingTimeInterval(6)).contains("acme/broken"))
    }

    @Test mutating func aRepositoryInTheQueueOrOnRequestIsNotSkipped() {
        breakRepository()
        let date = start.addingTimeInterval(3)
        #expect(workspace.skippedUntil("acme/broken", at: date) != nil)
        workspace.toggleQueue(for: "acme/broken")
        #expect(workspace.skippedUntil("acme/broken", at: date) == nil)
        workspace.toggleQueue(for: "acme/broken")
        workspace.updateRepository(id: "acme/broken") { $0.mode = .manual }
        #expect(workspace.skippedUntil("acme/broken", at: date) == nil)
    }

    @Test(arguments: [AuditError.usageLimitReached(until: nil), .gitHub(.commandLineSignedOut), .agentNotFound, .notSaved])
    mutating func whatNoRepositoryCanCauseIsNeverCounted(error: AuditError) {
        breakRepository(with: error)
        #expect(drawn(at: start.addingTimeInterval(3)).contains("acme/broken"))
    }

    @Test mutating func aFailureInTheFutureIsIgnored() {
        breakRepository(at: start.addingTimeInterval(365 * Self.day))
        #expect(drawn(at: start).contains("acme/broken"))
    }

    private mutating func breakRepository(with error: AuditError = broken, at date: Date? = nil) {
        let date = date ?? start
        fail("acme/broken", with: error, at: date)
        succeed("acme/a", at: date.addingTimeInterval(1))
        fail("acme/broken", with: error, at: date.addingTimeInterval(2))
    }

    /// One audit an hour and 12 a day.
    private mutating func simulate(
        days: Double,
        error: (Repository.ID, Date) -> AuditError?
    ) -> [Repository.ID: Int] {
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
            if let error = error(id, date) {
                pace.fail(with: error, isAutomatic: true, at: date)
                fail(id, with: error, at: date)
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

    private mutating func fail(_ id: Repository.ID, with error: AuditError = broken, at date: Date) {
        workspace.recordFailure(error, of: request(id), at: date)
    }

    private mutating func succeed(_ id: Repository.ID, at date: Date) {
        let answer = AgentAnswer(report: AuditReport(summary: "summary", findings: []), model: nil)
        workspace.record(AuditOutcome(commit: "abc123", answer: answer), of: request(id), at: date)
    }

    private func request(_ id: Repository.ID) -> AuditRequest {
        AuditRequest(repositoryID: id, agentID: "Claude Code")
    }
}
