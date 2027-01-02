import Foundation
@testable import OditCore
import Testing

struct NoticeTests {
    private static let finding = Fixtures.finding()
    private static let id = finding.id
    private static let failure = FailedAudit(repositoryID: "acme/tool", date: .distantPast, agentID: "a", error: .unexpected)
    private static let stop = Notice.auditsStopped(.repeatedFailures(last: failure))
    private static let newFindings = Notice.newFindings([finding, Fixtures.finding("AUD-0002")], in: "acme/payments")

    @Test(arguments: [
        (newFindings, NoticePlace.repository("acme/payments")),
        (.newFindings([finding], in: "acme/payments"), .finding(id)),
        (.news(.fixReady, of: finding), .fix(id)),
        (.news(.fixFailed(.unexpected), of: finding), .finding(id)),
        (.news(.answerReady, of: finding), .reviews(id)),
        (.news(.answerFailed(.unexpected), of: finding), .reviews(id)),
        (.news(.reviewComments(count: 2), of: finding), .reviews(id)),
        (.news(.merged, of: finding), .finding(id)),
        (.auditsStopped(.disconnected), .gitHubSettings),
        (stop, .audits("acme/tool")),
    ])
    func aClickOpensWhatTheNoticeIsAbout(notice: Notice, place: NoticePlace) {
        #expect(notice.place == place)
    }

    @Test func theLastNewsOfAFindingReplacesTheOlderOne() {
        #expect(Notice.news(.fixReady, of: Self.finding).id == Notice.news(.merged, of: Self.finding).id)
        #expect(Notice.news(.merged, of: Self.finding).id != Notice.news(.merged, of: Fixtures.finding("AUD-0002")).id)
        #expect(Self.newFindings.id != Notice.newFindings([Self.finding], in: "acme/tracker").id)
        #expect(Notice.auditsStopped(.disconnected).id == AuditsStop.disconnectedNoticeID)
        #expect(Self.stop.id == AuditsStop.failuresNoticeID)
    }

    @Test func theNoticesOfARepositoryAreTogether() {
        #expect(Self.newFindings.threadID == "acme/payments")
        #expect(Notice.news(.merged, of: Self.finding).threadID == "acme/payments")
        #expect(Self.stop.threadID == Notice.auditsStopped(.disconnected).threadID)
    }

    @Test(arguments: [
        (Screen.main(page: .repository("acme/payments"), tab: .findings, selection: []), newFindings, true),
        (.main(page: .findings(.toTriage), tab: .findings, selection: []), newFindings, true),
        (.main(page: .repository("acme/payments"), tab: .audits, selection: []), newFindings, false),
        (.main(page: .repository("acme/tracker"), tab: .findings, selection: []), newFindings, false),
        (.main(page: .queue, tab: .findings, selection: []), stop, true),
        (.main(page: .queue, tab: .findings, selection: []), .news(.fixFailed(.unexpected), of: finding), true),
        (.main(page: .queue, tab: .findings, selection: [id]), .news(.fixReady, of: finding), true),
        (.main(page: .queue, tab: .findings, selection: [id, "AUD-0002"]), .news(.fixReady, of: finding), false),
        (.main(page: .repository("acme/payments"), tab: .findings, selection: []), .news(.merged, of: finding), false),
        (.main(page: .queue, tab: .findings, selection: [id]), .news(.answerFailed(.unexpected), of: finding), false),
        (.fix(id), .news(.fixReady, of: finding), true),
        (.fix(id), .news(.reviewComments(count: 1), of: finding), false),
        (.reviews(id), .news(.reviewComments(count: 1), of: finding), true),
        (.reviews("AUD-0002"), .news(.answerReady, of: finding), false),
        (.reviews(id), stop, false),
    ])
    func whatTheFrontWindowShows(screen: Screen, notice: Notice, isShown: Bool) {
        #expect(screen.shows(notice) == isShown)
    }

    @Test(arguments: [
        (NoticePlace.fix(id), FindingStatus.fixReady, NoticePlace.fix(id)),
        (.fix(id), .pullRequestCreated, .finding(id)),
        (.reviews(id), .pullRequestCreated, .reviews(id)),
        (.reviews(id), .fixed, .finding(id)),
        (.finding(id), .fixed, .finding(id)),
        (.fix("AUD-0009"), .fixReady, nil),
        (.finding("AUD-0009"), .fixReady, nil),
        (.repository("acme/payments"), .toTriage, .repository("acme/payments")),
    ] as [(NoticePlace, FindingStatus, NoticePlace?)])
    func anOldNoticeOpensWhatIsLeft(place: NoticePlace, status: FindingStatus, expected: NoticePlace?) {
        let workspace = Fixtures.workspace(findings: [Fixtures.finding(status: status)])
        #expect(place.current(in: workspace) == expected)
    }

    @Test func theWorstFindingHasTheHighestSeverity() {
        let findings = [
            Fixtures.finding("AUD-0001", severity: .medium, impact: 5),
            Fixtures.finding("AUD-0002", severity: .high, impact: 1),
            Fixtures.finding("AUD-0003", severity: .high, impact: 2),
        ]
        #expect(findings.worst?.id == "AUD-0003")
        #expect([Finding]().worst == nil)
    }
}
