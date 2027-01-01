import Foundation

/// Decides when the pull requests of the findings are checked again.
public struct PullRequestPace: Equatable, Sendable {
    static let visibleInterval: TimeInterval = 15
    static let openedInterval: TimeInterval = 5
    static let openedPeriod: TimeInterval = 600
    static let slowInterval: TimeInterval = 120
    static let defaultPause: TimeInterval = 300

    public var isWindowVisible = false
    private var checks: [URL: Date] = [:]
    private var openings: [URL: Date] = [:]
    private var failures: Set<URL> = []
    private var pauseEnd: Date?

    public init() {}

    /// Opening a pull request is what a person does right before merging it.
    public mutating func open(_ page: URL, at date: Date) {
        openings[page] = date
    }

    public mutating func start(_ pages: Set<URL>, at date: Date) {
        for page in pages {
            checks[page] = date
        }
        failures.subtract(pages)
    }

    /// Without a connection no request reaches GitHub, so there is nothing to spare by waiting longer.
    public mutating func fail(_ page: URL, with error: GitHubError, at date: Date) {
        switch error {
        case .offline: break
        case .rateLimited(let end): pause(until: end ?? date.addingTimeInterval(Self.defaultPause))
        default: failures.insert(page)
        }
    }

    /// A pause asked by GitHub still holds.
    public mutating func checkNow() {
        checks = [:]
    }

    public func duePages(of findings: [Finding], at date: Date) -> Set<URL> {
        Set(nextChecks(of: findings, at: date).filter { $0.date <= date }.map(\.page))
    }

    public func delay(for findings: [Finding], at date: Date) -> TimeInterval? {
        nextChecks(of: findings, at: date).map(\.date).min().map { max($0.timeIntervalSince(date), 0) }
    }

    private mutating func pause(until end: Date) {
        pauseEnd = max(pauseEnd ?? .distantPast, end)
    }

    private func nextChecks(of findings: [Finding], at date: Date) -> [(page: URL, date: Date)] {
        findings.compactMap(\.localFix).compactMap { fix in
            fix.pullRequest.map { ($0, nextCheck(of: $0, state: fix.pullRequestState, at: date)) }
        }
    }

    private func nextCheck(of page: URL, state: PullRequestState?, at date: Date) -> Date {
        let planned = checks[page]?.addingTimeInterval(interval(of: page, state: state, at: date))
        return max(planned ?? .distantPast, pauseEnd ?? .distantPast)
    }

    private func interval(of page: URL, state: PullRequestState?, at date: Date) -> TimeInterval {
        if failures.contains(page) { return Self.slowInterval }
        if wasJustOpened(page, at: date) { return Self.openedInterval }
        return isWindowVisible && state != .closed ? Self.visibleInterval : Self.slowInterval
    }

    private func wasJustOpened(_ page: URL, at date: Date) -> Bool {
        openings[page].map { date.timeIntervalSince($0) < Self.openedPeriod } ?? false
    }
}
