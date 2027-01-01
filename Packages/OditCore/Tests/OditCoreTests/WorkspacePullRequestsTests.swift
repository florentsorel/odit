import Foundation
@testable import OditCore
import Testing

struct WorkspacePullRequestsTests {
    private static let id = "AUD-0001"
    private let page = URL(string: "https://github.com/acme/payments/pull/7")!
    private var workspace = Fixtures.workspace(findings: [Fixtures.finding(id), Fixtures.finding("AUD-0002")])

    init() throws {
        let fix = LocalFix(branch: "b", baseCommit: "c", summary: "Done.", agentID: "a", model: nil, date: .distantPast)
        try workspace.apply(.fixLocally, toFinding: Self.id)
        workspace.finishFix(of: Self.id, with: fix)
        workspace.finishPullRequest(of: Self.id, at: page)
    }

    private var finding: Finding? { workspace.finding(id: Self.id) }

    @Test mutating func aMergedPullRequestClosesItsFinding() throws {
        #expect(workspace.findingsWithPullRequest.map(\.id) == [Self.id])
        #expect(finding?.pullRequestNumber == 7)
        workspace.follow(.merged, of: Self.id, at: .distantPast)
        #expect(finding?.status == .fixed)
        #expect(finding?.closingDate == .distantPast)
        #expect(finding?.pullRequestNumber == 7)
        #expect(finding?.mergedPullRequest == page)
        workspace.finishCleanUp(of: Self.id, keepsFix: false)
        #expect(finding?.pullRequestNumber == 7)
        #expect(finding?.localFix == nil)
        #expect(workspace.findingsWithPullRequest.isEmpty)
        try workspace.apply(.reopen, toFinding: Self.id)
        #expect(finding?.status == .toTriage)
        #expect(finding?.mergedPullRequest == nil)
    }

    @Test mutating func aMergedFixIsFollowedUntilItIsCleanedUp() {
        workspace.follow(.merged, of: Self.id)
        #expect(finding?.localFix?.pullRequest == page)
        #expect(workspace.findingsWithPullRequest.map(\.id) == [Self.id])
    }

    @Test mutating func whatWasNotMergedCanBeReviewedAgain() throws {
        workspace.follow(.merged, of: Self.id)
        workspace.finishCleanUp(of: Self.id, keepsFix: true)
        #expect(finding?.status == .fixed)
        #expect(finding?.localFix != nil)
        #expect(workspace.findingsWithPullRequest.isEmpty)
        try workspace.apply(.reopen, toFinding: Self.id)
        #expect(finding?.status == .fixReady)
    }

    @Test mutating func aReviewAnsweredButNotPushedSurvivesTheMerge() throws {
        let answer = ReviewFix(threadIDs: ["T1"], title: nil, summary: "Done.", agentID: "a", model: nil)
        workspace.finishReviewFix(of: Self.id, with: answer)
        workspace.follow(.merged, of: Self.id)
        workspace.finishCleanUp(of: Self.id, keepsFix: true)
        try workspace.apply(.reopen, toFinding: Self.id)
        #expect(finding?.status == .fixReady)
        #expect(finding?.localFix?.reviewFix == answer)
    }

    @Test mutating func aClosedPullRequestLeavesTheChoice() {
        workspace.follow(.closed, of: Self.id)
        #expect(finding?.status == .pullRequestCreated)
        #expect(finding?.localFix?.pullRequestState == .closed)
        workspace.follow(.open, of: Self.id)
        #expect(finding?.localFix?.pullRequestState == .open)
        #expect(workspace.findingsWithPullRequest.count == 1)
    }

    /// An older version let the person mark it as fixed while its pull request was open.
    @Test mutating func aFindingMarkedAsFixedIsStillFollowed() {
        workspace.findings[0].status = .fixed
        workspace.findings[0].closingDate = .distantPast
        #expect(workspace.findingsWithPullRequest.map(\.id) == [Self.id])
        workspace.follow(.merged, of: Self.id)
        workspace.finishCleanUp(of: Self.id, keepsFix: false)
        #expect(finding?.closingDate == .distantPast)
        #expect(finding?.status == .fixed)
        #expect(finding?.localFix == nil)
    }

    @Test mutating func aFindingWithoutPullRequestIsLeftAlone() {
        workspace.follow(.merged, of: "AUD-0002")
        #expect(workspace.finding(id: "AUD-0002")?.status == .toTriage)
    }

    /// Saved by a version that did not follow pull requests.
    @Test func anOlderHistoryIsStillRead() throws {
        let data = try JSONEncoder().encode(finding)
        var saved = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        var fix = try #require(saved["localFix"] as? [String: Any])
        fix["pullRequestState"] = nil
        saved["localFix"] = fix
        let read = try JSONDecoder().decode(Finding.self, from: JSONSerialization.data(withJSONObject: saved))
        #expect(read.localFix?.pullRequest == page)
        #expect(read.localFix?.pullRequestState == nil)
    }
}
