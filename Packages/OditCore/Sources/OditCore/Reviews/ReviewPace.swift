import Foundation

/// Decides when the remarks of an open pull request are read again. Each reading counts in the limit of requests of the
/// account, even when nothing changed. Without a window, they are read only to tell the person about new ones.
public struct ReviewPace: Equatable, Sendable {
    static let visibleInterval: TimeInterval = 120
    static let hiddenInterval: TimeInterval = 900

    private var readings: [URL: Date] = [:]
    private var pauseEnd: Date?

    public init() {}

    public mutating func start(_ page: URL, at date: Date) {
        readings[page] = date
    }

    public mutating func fail(with error: GitHubError, at date: Date) {
        guard case .rateLimited(let end) = error else { return }
        pauseEnd = end ?? date.addingTimeInterval(PullRequestPace.defaultPause)
    }

    /// A pause asked by GitHub still holds.
    public mutating func readNow() {
        readings = [:]
    }

    public func isPaused(at date: Date) -> Bool {
        pauseEnd.map { date < $0 } ?? false
    }

    public func isDue(_ page: URL, isWindowVisible: Bool, at date: Date) -> Bool {
        guard !isPaused(at: date) else { return false }
        guard let reading = readings[page] else { return true }
        return date.timeIntervalSince(reading) >= (isWindowVisible ? Self.visibleInterval : Self.hiddenInterval)
    }
}
