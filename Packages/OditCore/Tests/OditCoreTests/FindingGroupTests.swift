import Foundation
@testable import OditCore
import Testing

struct FindingGroupTests {
    /// A Wednesday, in a week that starts on Monday.
    private let now = Date(timeIntervalSince1970: 1_750_248_000)
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .iso8601)
        calendar.timeZone = .gmt
        return calendar
    }

    @Test func closedFindingsAreGroupedByPeriodFromTheLatest() throws {
        let findings = [
            try closed("AUD-0001", daysAgo: 0), Fixtures.finding("AUD-0002"), try closed("AUD-0003", daysAgo: 2),
            try closed("AUD-0004", daysAgo: 3), try closed("AUD-0005", daysAgo: 1), Fixtures.finding("AUD-0006", impact: 5),
            Fixtures.finding("AUD-0007", status: .fixed),
        ]
        let groups = FindingGroup.groups(of: findings, now: now, calendar: calendar)
        #expect(groups.map(\.kind) == [.open, .closed(.today), .closed(.thisWeek), .closed(.earlier)])
        #expect(groups.map { $0.findings.map(\.id) } == [
            ["AUD-0006", "AUD-0002"], ["AUD-0001"], ["AUD-0005", "AUD-0003"], ["AUD-0004", "AUD-0007"],
        ])
    }

    @Test func anEmptyGroupIsNotShown() {
        #expect(FindingGroup.groups(of: []).isEmpty)
        #expect(FindingGroup.groups(of: [Fixtures.finding()]).map(\.kind) == [.open])
    }

    @Test(arguments: [
        (FindingScope.open, [FindingStatus.toTriage, .fixingLocally, .fixReady, .pullRequestCreated, .handedToRemoteAgent, .ticketCreated]),
        (.closed, [.fixed, .rejected]), (.fixed, [.fixed]), (.rejected, [.rejected]), (.all, FindingStatus.allCases),
    ])
    func aScopeKeepsItsStatuses(scope: FindingScope, statuses: [FindingStatus]) {
        #expect(FindingStatus.allCases.filter(scope.contains) == statuses)
    }

    @Test func closingKeepsTheDateAndReopeningForgetsIt() throws {
        var finding = Fixtures.finding()
        try finding.apply(.markAsFixed, at: now)
        #expect(finding.closingDate == now)
        try finding.apply(.reopen, at: now)
        #expect(finding.closingDate == nil)
        try finding.apply(.reject, reason: "On purpose", at: now)
        #expect(finding.closingDate == now)
    }

    private func closed(_ id: String, daysAgo: Int) throws -> Finding {
        var finding = Fixtures.finding(id)
        try finding.apply(.markAsFixed, at: now.addingTimeInterval(-86_400 * Double(daysAgo)))
        return finding
    }
}
