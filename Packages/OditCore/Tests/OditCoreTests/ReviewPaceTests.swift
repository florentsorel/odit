import Foundation
@testable import OditCore
import Testing

struct ReviewPaceTests {
    private let page = URL(string: "https://github.com/acme/payments/pull/7")!
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private var pace = ReviewPace()

    @Test(arguments: [true, false])
    func theRemarksAreReadAtOnceTheFirstTime(isVisible: Bool) {
        #expect(pace.isDue(page, isWindowVisible: isVisible, at: start))
    }

    @Test(arguments: [(119.0, true, false), (120, true, true), (899, false, false), (900, false, true)])
    mutating func theyAreReadLessOftenWithoutAWindow(wait: TimeInterval, isVisible: Bool, expected: Bool) {
        pace.start(page, at: start)
        #expect(pace.isDue(page, isWindowVisible: isVisible, at: start.addingTimeInterval(wait)) == expected)
    }

    @Test mutating func comingBackToTheAppReadsThemAtOnce() {
        pace.start(page, at: start)
        pace.readNow()
        #expect(pace.isDue(page, isWindowVisible: false, at: start))
    }

    @Test(arguments: [(1800.0 as TimeInterval?, 1800.0), (nil, 300)])
    mutating func nothingIsReadWhenGitHubAsksToWait(wait: TimeInterval?, expected: TimeInterval) {
        pace.fail(with: .rateLimited(until: wait.map(start.addingTimeInterval)), at: start)
        pace.readNow()
        #expect(!pace.isDue(page, isWindowVisible: true, at: start.addingTimeInterval(expected - 1)))
        #expect(pace.isDue(page, isWindowVisible: true, at: start.addingTimeInterval(expected)))
    }

    @Test mutating func anotherFailureDoesNotPauseTheReadings() {
        pace.fail(with: .unexpected, at: start)
        #expect(!pace.isPaused(at: start))
    }
}
