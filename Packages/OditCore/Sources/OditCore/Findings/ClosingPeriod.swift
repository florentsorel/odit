import Foundation

public enum ClosingPeriod: CaseIterable, Sendable {
    case today
    case thisWeek
    case earlier

    /// A finding closed by a version that did not keep the date counts as an earlier one.
    init(_ date: Date?, now: Date, calendar: Calendar) {
        guard let date else {
            self = .earlier
            return
        }
        if calendar.isDate(date, inSameDayAs: now) {
            self = .today
        } else if calendar.isDate(date, equalTo: now, toGranularity: .weekOfYear) {
            self = .thisWeek
        } else {
            self = .earlier
        }
    }
}
