import Foundation
@testable import OditCore
import Testing

struct WorkspaceAuditsTests {
    private let date = Date(timeIntervalSince1970: 1_800_000_000)
    private var workspace = Fixtures.workspace(findings: [Fixtures.finding("AUD-0041", title: "No timeout")])

    @Test mutating func newFindingsAreNumberedAfterTheKnownOnes() {
        record(["No index", "No limit"])
        #expect(workspace.findings.map(\.id) == ["AUD-0041", "AUD-0042", "AUD-0043"])
        #expect(workspace.finding(id: "AUD-0042")?.status == .toTriage)
        #expect(workspace.finding(id: "AUD-0042")?.commit == "abc123")
    }

    @Test mutating func aKnownFindingIsNotAddedTwice() {
        record(["no TIMEOUT", "No index"])
        #expect(workspace.findings.map(\.title) == ["No timeout", "No index"])
        #expect(workspace.audits.first?.findingCount == 1)
    }

    @Test(arguments: [
        ([["a.go:1"], ["a.go:1"]], 1),
        ([["a.go:1"], []], 1),
        ([[], ["a.go:1"]], 1),
        ([[], []], 1),
        ([[], ["a.go:1"], ["b.go:1"]], 2),
        ([["a.go:1"], [], ["b.go:1"]], 2),
        ([["a.go:1"], ["a.go:9"]], 2),
        ([["a.go:1"], ["b.go:1"]], 2),
    ])
    mutating func aTitleGivenTwiceIsARepeatOnlyInTheSamePlace(places: [[String]], expected: Int) {
        record(places.map { finding("No index", in: $0) })
        #expect(workspace.findings.count == expected + 1)
        #expect(Set(workspace.findings.map(\.id)).count == expected + 1)
    }

    /// The lines moved since the first audit.
    @Test(arguments: [("a.go:5", 2), ("b.go:5", 2), ("c.go:5", 3)])
    mutating func theNextAuditRecognizesEachPlace(place: String, expected: Int) {
        workspace.deleteFindings(ids: ["AUD-0041"])
        record([finding("No index", in: ["a.go:1"]), finding("No index", in: ["b.go:1"])])
        record([finding("No index", in: [place])])
        #expect(workspace.findings.count == expected)
    }

    @Test mutating func aFixThatDidNotWorkIsSeenNextToTheSameProblemElsewhere() throws {
        workspace.deleteFindings(ids: ["AUD-0041"])
        record([finding("No index", in: ["a.go:1"]), finding("No index", in: ["b.go:1"])])
        try workspace.apply(.markAsFixed, toFinding: "AUD-0001")
        record([finding("No index", in: ["a.go:1"]), finding("No index", in: ["b.go:1"])])
        #expect(workspace.findings.map { $0.locations.map(\.path) } == [["a.go"], ["b.go"], ["a.go"]])
    }

    @Test mutating func aRejectedFindingDoesNotComeBackInAnotherFile() throws {
        workspace.deleteFindings(ids: ["AUD-0041"])
        record([finding("No index", in: ["a.go:1"])])
        try workspace.apply(.reject, reason: "On purpose", toFinding: "AUD-0001")
        record([finding("No index", in: ["b.go:1"])])
        #expect(workspace.findings.count == 1)
    }

    /// The first finding is in a.go and rejected, the second one in b.go and fixed.
    @Test(arguments: [(["b.go:9"], 3), (["a.go:9"], 2), (["a.go:9", "b.go:9"], 2), (["c.go:1"], 2), ([], 2)])
    mutating func aFixThatDidNotWorkIsSeenDespiteARejectionElsewhere(places: [String], expected: Int) throws {
        workspace.deleteFindings(ids: ["AUD-0041"])
        record([finding("No index", in: ["a.go:1"]), finding("No index", in: ["b.go:1"])])
        try workspace.apply(.reject, reason: "On purpose", toFinding: "AUD-0001")
        try workspace.apply(.markAsFixed, toFinding: "AUD-0002")
        record([finding("No index", in: places)])
        #expect(workspace.findings.count == expected)
    }

    @Test mutating func aFailureLeavesATraceThatIsNotASuccess() throws {
        record([String](), summary: "first")
        workspace.recordFailure(.timeLimitReached(.audit), of: request(), at: date.addingTimeInterval(60))
        let past = workspace.pastAudits(of: "acme/payments")
        #expect(past.map(\.date) == [date.addingTimeInterval(60), date])
        guard case .failed(let failure) = past.first else { Issue.record("The failure is missing"); return }
        #expect(failure.error == .timeLimitReached(.audit))
        #expect(failure.agentID == "Claude Code")
        #expect(workspace.repository(id: "acme/payments")?.lastAudit == date)
        #expect(request().pastSummaries == ["first"])
        #expect(workspace.pastAudits(of: "acme/tracker").isEmpty)
        #expect(Workspace(choices: workspace.choices, history: workspace.history) == workspace)
    }

    @Test(arguments: [(FindingAction.markAsFixed, 2), (.reject, 1)])
    mutating func onlyAFixedFindingCanComeBack(action: FindingAction, expected: Int) throws {
        try workspace.apply(action, reason: "On purpose", toFinding: "AUD-0041")
        record(["No timeout"])
        #expect(workspace.findings.count == expected)
    }

    @Test mutating func aDeletedFindingIsForgotten() {
        workspace.deleteFindings(ids: ["AUD-0041"])
        #expect(workspace.findings.isEmpty)
        #expect(request().knownFindings.isEmpty)
        record(["No timeout"])
        #expect(workspace.findings.map(\.title) == ["No timeout"])
    }

    @Test mutating func anAuditLeavesTheQueueAndIsRemembered() {
        workspace.toggleQueue(for: "acme/payments")
        record([String]())
        #expect(workspace.queuedRepositories.isEmpty)
        #expect(workspace.repository(id: "acme/payments")?.lastAudit == date)
        #expect(workspace.audits(of: "acme/payments").map(\.summary) == ["summary"])
        #expect(workspace.audits(of: "acme/tracker").isEmpty)
    }

    @Test mutating func theNextAuditKnowsThePastOnes() {
        for number in 1...6 {
            record([String](), summary: "part \(number)", at: date.addingTimeInterval(Double(number)))
        }
        let request = request()
        #expect(request.pastSummaries == ["part 6", "part 5", "part 4", "part 3", "part 2"])
        #expect(request.knownFindings.map(\.title) == ["No timeout"])
    }

    @Test mutating func scoresStayOnTheScale() {
        record(["Odd"], impact: 9, effort: 0)
        #expect(workspace.findings.last?.impact == 5)
        #expect(workspace.findings.last?.effort == 1)
    }

    private func request() -> AuditRequest {
        workspace.auditRequest(for: "acme/payments", agentID: "Claude Code", tuning: AgentTuning(), language: "English")
    }

    private mutating func record(
        _ titles: [String],
        summary: String = "summary",
        impact: Int = 3,
        effort: Int = 3,
        at date: Date? = nil
    ) {
        record(titles.map { finding($0, impact: impact, effort: effort) }, summary: summary, at: date)
    }

    private mutating func record(_ findings: [ReportedFinding], summary: String = "summary", at date: Date? = nil) {
        let answer = AgentAnswer(report: AuditReport(summary: summary, findings: findings), model: nil)
        workspace.record(AuditOutcome(commit: "abc123", answer: answer), of: request(), at: date ?? self.date)
    }

    private func finding(_ title: String, in places: [String] = [], impact: Int = 3, effort: Int = 3) -> ReportedFinding {
        ReportedFinding(
            title: title, category: .reliability, severity: .high, impact: impact, exposure: 3, confidence: 3,
            effort: effort, proof: "proof", fix: "fix",
            locations: places.map { place in
                let parts = place.split(separator: ":")
                return SourceLocation(path: String(parts[0]), line: Int(parts[1])!)
            }
        )
    }
}
