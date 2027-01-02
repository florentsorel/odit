import Foundation
@testable import OditCore
import Testing

struct NewReviewCommentsTests {
    private static let id = "AUD-0001"
    private var workspace = Fixtures.workspace(findings: [Fixtures.finding(id)])

    init() throws {
        let fix = LocalFix(branch: "b", baseCommit: "c", summary: "Done.", agentID: "a", model: nil, date: .distantPast)
        try workspace.apply(.fixLocally, toFinding: Self.id)
        workspace.finishFix(of: Self.id, with: fix)
        workspace.finishPullRequest(of: Self.id, at: URL(string: "https://github.com/acme/payments/pull/7")!)
    }

    @Test mutating func aRemarkIsNewOnce() {
        #expect(!learn([]))
        #expect(learn([thread("T1")]))
        #expect(!learn([thread("T1")]))
        #expect(!learn([]))
        #expect(!learn([thread("T1")]))
        #expect(learn([thread("T1"), thread("T2")]))
    }

    @Test mutating func theRemarksOfThePersonAreNotNews() {
        #expect(!learn([thread("T1", by: "me")]))
        #expect(learn([thread("T1", by: "me"), thread("T2")]))
    }

    @Test mutating func theRemarksOfAnOlderVersionCanBeOld() {
        workspace.findings[0].localFix?.knownThreadIDs = nil
        #expect(!learn([thread("T1")]))
        #expect(learn([thread("T1"), thread("T2")]))
    }

    @Test mutating func aFindingWithoutAFixHasNoRemark() {
        workspace.findings[0].localFix = nil
        #expect(!learn([thread("T1")]))
    }

    private mutating func learn(_ threads: [ReviewThread]) -> Bool {
        workspace.learn(threads, of: Self.id, login: "me")
    }

    private func thread(_ id: String, by author: String = "octocat") -> ReviewThread {
        ReviewThread(id: id, comments: [.init(author: author, isBot: false, body: "Rename it.", page: nil)])
    }
}
