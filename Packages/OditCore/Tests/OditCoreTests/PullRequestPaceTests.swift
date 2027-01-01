import Foundation
@testable import OditCore
import Testing

struct PullRequestPaceTests {
    private let page = URL(string: "https://github.com/acme/payments/pull/7")!
    private let other = URL(string: "https://github.com/acme/payments/pull/8")!
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private var pace = PullRequestPace()

    init() {
        pace.isWindowVisible = true
    }

    @Test func nothingIsCheckedWithoutAPullRequest() {
        #expect(pace.delay(for: [Fixtures.finding()], at: start) == nil)
        #expect(pace.duePages(of: [Fixtures.finding()], at: start).isEmpty)
    }

    @Test func aPullRequestIsCheckedAtOnceTheFirstTime() {
        #expect(pace.delay(for: [finding(page)], at: start) == 0)
        #expect(pace.duePages(of: [finding(page), finding(other)], at: start) == [page, other])
    }

    @Test(arguments: [(true, PullRequestState.open, 15.0), (true, .closed, 120), (false, .open, 120)])
    mutating func thePaceFollowsWhatThePersonCanSee(isVisible: Bool, state: PullRequestState, expected: TimeInterval) {
        pace.isWindowVisible = isVisible
        pace.start([page], at: start)
        #expect(pace.delay(for: [finding(page, state)], at: start) == expected)
        #expect(pace.duePages(of: [finding(page, state)], at: start).isEmpty)
        #expect(pace.duePages(of: [finding(page, state)], at: start.addingTimeInterval(expected)) == [page])
    }

    @Test mutating func anOpenedPullRequestIsCheckedMoreOftenForAWhile() {
        pace.isWindowVisible = false
        pace.open(page, at: start)
        pace.start([page, other], at: start)
        #expect(pace.delay(for: [finding(page), finding(other)], at: start) == 5)
        #expect(pace.duePages(of: [finding(page), finding(other)], at: start.addingTimeInterval(5)) == [page])
        let later = start.addingTimeInterval(600)
        pace.start([page], at: later)
        #expect(pace.delay(for: [finding(page)], at: later) == 120)
    }

    @Test mutating func comingBackToTheAppChecksAtOnce() {
        pace.start([page], at: start)
        pace.checkNow()
        #expect(pace.duePages(of: [finding(page)], at: start) == [page])
    }

    @Test(arguments: [(GitHubError.unexpected, 120.0), (.unauthorized, 120), (.offline, 15)])
    mutating func aFailureIsTriedAgainLater(error: GitHubError, expected: TimeInterval) {
        pace.start([page], at: start)
        pace.fail(page, with: error, at: start)
        #expect(pace.delay(for: [finding(page)], at: start) == expected)
        pace.start([page], at: start)
        #expect(pace.delay(for: [finding(page)], at: start) == 15)
    }

    @Test(arguments: [(1800.0 as TimeInterval?, 1800.0), (nil, 300)])
    mutating func nothingIsCheckedWhenGitHubAsksToWait(wait: TimeInterval?, expected: TimeInterval) {
        pace.open(page, at: start)
        pace.start([page], at: start)
        pace.fail(page, with: .rateLimited(until: wait.map(start.addingTimeInterval)), at: start)
        pace.checkNow()
        #expect(pace.delay(for: [finding(page), finding(other)], at: start) == expected)
        #expect(pace.duePages(of: [finding(page), finding(other)], at: start).isEmpty)
        #expect(pace.duePages(of: [finding(page)], at: start.addingTimeInterval(expected)) == [page])
    }

    private func finding(_ page: URL, _ state: PullRequestState = .open) -> Finding {
        var finding = Fixtures.finding(status: .pullRequestCreated)
        finding.localFix = LocalFix(branch: "b", baseCommit: "c", summary: "Done.", agentID: "a", model: nil, date: .distantPast)
        finding.localFix?.pullRequest = page
        finding.localFix?.pullRequestState = state
        return finding
    }
}
