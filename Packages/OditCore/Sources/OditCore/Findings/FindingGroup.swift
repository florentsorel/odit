import Foundation

public struct FindingGroup: Identifiable, Equatable, Sendable {
    public enum Kind: Hashable, Sendable {
        case open
        case closed(ClosingPeriod)
    }

    public let kind: Kind
    public let findings: [Finding]

    public var id: Kind { kind }

    /// What is open comes first in the order of the triage, then what is closed from the latest to the oldest.
    public static func groups(
        of findings: [Finding],
        now: Date = .now,
        calendar: Calendar = .current
    ) -> [FindingGroup] {
        let open = findings.filter { !$0.status.isClosed }.sorted(by: Finding.triageOrder)
        let closed = Dictionary(grouping: findings.filter(\.status.isClosed)) {
            ClosingPeriod($0.closingDate, now: now, calendar: calendar)
        }
        let periods = ClosingPeriod.allCases.map { period in
            FindingGroup(kind: .closed(period), findings: (closed[period] ?? []).sorted(by: Finding.latestClosedFirst))
        }
        return ([FindingGroup(kind: .open, findings: open)] + periods).filter { !$0.findings.isEmpty }
    }
}
