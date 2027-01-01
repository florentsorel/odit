import Foundation
import OditCore
import Testing

struct WorkspaceFixesTests {
    private var workspace = Fixtures.workspace(findings: [Fixtures.finding("AUD-0001"), Fixtures.finding("AUD-0002")])
    private let fix = LocalFix(
        branch: "fix/aud-0001", baseCommit: "abc", summary: "Done.", agentID: "Claude Code", model: nil, date: .distantPast
    )

    @Test mutating func aFinishedFixWaitsForItsReview() throws {
        try workspace.apply(.fixLocally, toFinding: "AUD-0001")
        workspace.finishFix(of: "AUD-0001", with: fix)
        #expect(workspace.finding(id: "AUD-0001")?.status == .fixReady)
        #expect(workspace.finding(id: "AUD-0001")?.localFix == fix)
        #expect(workspace.findings(matching: .inProgress).map(\.id) == ["AUD-0001"])
    }

    @Test mutating func aDiscardedFixGoesBackToTriage() throws {
        try workspace.apply(.fixLocally, toFinding: "AUD-0001")
        workspace.finishFix(of: "AUD-0001", with: fix)
        try workspace.apply(.discardFix, toFinding: "AUD-0001")
        #expect(workspace.finding(id: "AUD-0001")?.status == .toTriage)
        #expect(workspace.finding(id: "AUD-0001")?.localFix == nil)
    }

    @Test mutating func aReopenedFindingKeepsItsFix() throws {
        try workspace.apply(.fixLocally, toFinding: "AUD-0001")
        workspace.finishFix(of: "AUD-0001", with: fix)
        try workspace.apply(.markAsFixed, toFinding: "AUD-0001")
        try workspace.apply(.reopen, toFinding: "AUD-0001")
        #expect(workspace.finding(id: "AUD-0001")?.status == .fixReady)
        #expect(workspace.finding(id: "AUD-0001")?.localFix == fix)
    }

    @Test mutating func aPullRequestIsKeptWithItsFix() throws {
        let url = try #require(URL(string: "https://github.com/acme/payments/pull/7"))
        try workspace.apply(.fixLocally, toFinding: "AUD-0001")
        workspace.finishFix(of: "AUD-0001", with: fix)
        workspace.finishPullRequest(of: "AUD-0001", at: url)
        #expect(workspace.finding(id: "AUD-0001")?.status == .pullRequestCreated)
        #expect(workspace.finding(id: "AUD-0001")?.localFix?.pullRequest == url)
        workspace.follow(.merged, of: "AUD-0001")
        try workspace.apply(.reopen, toFinding: "AUD-0001")
        #expect(workspace.finding(id: "AUD-0001")?.status == .pullRequestCreated)
        workspace.follow(.merged, of: "AUD-0001")
        #expect(workspace.finding(id: "AUD-0001")?.status == .fixed)
    }

    @Test mutating func aFixThatEndsTooLateIsIgnored() {
        workspace.finishFix(of: "AUD-0002", with: fix)
        #expect(workspace.finding(id: "AUD-0002")?.status == .toTriage)
        #expect(workspace.finding(id: "AUD-0002")?.localFix == nil)
    }

    @Test mutating func anInterruptedFixCanBeStartedAgain() throws {
        try workspace.apply(.fixLocally, toFinding: "AUD-0001")
        workspace.cancelInterruptedFixes()
        #expect(workspace.finding(id: "AUD-0001")?.status == .toTriage)
    }
}
