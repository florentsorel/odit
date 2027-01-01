import Foundation
import Synchronization

final class TestClock: Sendable {
    let start = Date(timeIntervalSince1970: 1_800_000_000)
    private let recorded = Mutex<[Int64]>([])

    var sleeps: [Int64] { recorded.withLock { $0 } }
    var now: Date { start.addingTimeInterval(TimeInterval(sleeps.reduce(0, +))) }

    func sleep(_ duration: Duration) {
        recorded.withLock { $0.append(duration.components.seconds) }
    }
}
