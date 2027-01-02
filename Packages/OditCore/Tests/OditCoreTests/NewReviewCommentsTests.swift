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

    @Test mutating func theRemarksOfAnOlderVersionCanBeOld() throws {
        workspace.findings = [try readFromOlderVersion(workspace.findings[0])]
        #expect(workspace.findings[0].localFix?.pullRequest != nil)
        #expect(!learn([thread("T1")]))
        workspace.findings = try JSONDecoder().decode([Finding].self, from: JSONEncoder().encode(workspace.findings))
        #expect(!learn([thread("T1")]))
        #expect(learn([thread("T1"), thread("T2")]))
    }

    @Test mutating func aFindingWithoutAFixHasNoRemark() {
        workspace.findings[0].localFix = nil
        #expect(!learn([thread("T1")]))
    }

    private func readFromOlderVersion(_ finding: Finding) throws -> Finding {
        var saved = try #require(try JSONSerialization.jsonObject(with: JSONEncoder().encode(finding)) as? [String: Any])
        var fix = try #require(saved["localFix"] as? [String: Any])
        #expect(fix.removeValue(forKey: "knownThreadIDs") != nil)
        saved["localFix"] = fix
        return try JSONDecoder().decode(Finding.self, from: JSONSerialization.data(withJSONObject: saved))
    }

    private mutating func learn(_ threads: [ReviewThread]) -> Bool {
        workspace.learn(threads, of: Self.id, login: "me")
    }

    private func thread(_ id: String, by author: String = "octocat") -> ReviewThread {
        ReviewThread(id: id, comments: [.init(author: author, isBot: false, body: "Rename it.", page: nil)])
    }
}
