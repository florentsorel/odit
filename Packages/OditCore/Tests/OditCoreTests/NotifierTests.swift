import Foundation
@testable import OditCore
import Testing

@MainActor
struct NotifierTests {
    private let center = StubNoticeCenter()
    private let finding = Fixtures.finding()

    @Test func tellingNeverAsksForThePermission() async {
        await notifier().tell(.news(.merged, of: finding), on: nil)
        #expect(center.shown == [.news(.merged, of: finding)])
        #expect(center.askCount == 0)
    }

    @Test func nothingIsToldOrAskedOnceTurnedOff() async {
        let notifier = notifier(isEnabled: false)
        await notifier.tell(.news(.merged, of: finding), on: nil)
        await notifier.askPermission()
        #expect(center.shown.isEmpty)
        #expect(center.askCount == 0)
    }

    @Test func anAuditWithNothingNewIsSilent() async {
        await notifier().tell(.newFindings([], in: "acme/payments"), on: nil)
        #expect(center.shown.isEmpty)
    }

    @Test func whatIsOnScreenIsNotTold() async {
        await notifier().tell(.news(.fixReady, of: finding), on: .fix(finding.id))
        #expect(center.shown.isEmpty)
    }

    @Test func theFindingsNobodySawAreToldTogether() async {
        let notifier = notifier()
        let critical = Fixtures.finding("AUD-0001", severity: .critical)
        let low = Fixtures.finding("AUD-0002", severity: .low)
        let other = Fixtures.finding("AUD-0003", repositoryID: "acme/tracker")
        await notifier.tell(.newFindings([critical], in: "acme/payments"), on: nil)
        await notifier.tell(.newFindings([other], in: "acme/tracker"), on: nil)
        await notifier.tell(.newFindings([low], in: "acme/payments"), on: nil)
        notifier.personCameBack()
        await notifier.tell(.newFindings([low], in: "acme/payments"), on: nil)
        #expect(center.shown == [
            .newFindings([critical], in: "acme/payments"),
            .newFindings([other], in: "acme/tracker"),
            .newFindings([critical, low], in: "acme/payments"),
            .newFindings([low], in: "acme/payments"),
        ])
    }

    @Test(arguments: [
        (Screen.main(page: .repository("acme/payments"), tab: .findings, selection: []), 1),
        (.main(page: .findings(.toTriage), tab: .findings, selection: []), 1),
        (.main(page: .repository("acme/payments"), tab: .audits, selection: []), 2),
        (.main(page: .repository("acme/tracker"), tab: .findings, selection: []), 2),
        (.fix("AUD-0001"), 2),
    ])
    func theFindingsThePersonSawAreNotToldAgain(screen: Screen, expectedCount: Int) async {
        let notifier = notifier()
        let second = Fixtures.finding("AUD-0002")
        await notifier.tell(.newFindings([finding], in: "acme/payments"), on: nil)
        notifier.personSees(screen)
        await notifier.tell(.newFindings([second], in: "acme/payments"), on: nil)
        #expect(center.shown.last == .newFindings([finding, second].suffix(expectedCount), in: "acme/payments"))
    }

    @Test func onlyAnAuditStartedByHandAsksForThePermission() async {
        await notifier().auditStarts(isAutomatic: true)
        #expect(center.askCount == 0)
        await notifier().auditStarts(isAutomatic: false)
        #expect(center.askCount == 1)
    }

    /// Turning the notifications off must not leave an old one behind.
    @Test(arguments: [true, false])
    func aStopThatIsOverIsWithdrawn(isStillEnabled: Bool) async {
        let notifier = notifier()
        let failure = FailedAudit(repositoryID: "acme/tool", date: .distantPast, agentID: "a", error: .unexpected)
        await notifier.tell(.auditsStopped(.disconnected), on: nil)
        await notifier.tell(.auditsStopped(.repeatedFailures(last: failure)), on: nil)
        notifier.isEnabled = isStillEnabled
        notifier.withdraw(AuditsStop.disconnectedNoticeID)
        #expect(center.withdrawn == [center.shown[0].id])
        notifier.withdraw(AuditsStop.failuresNoticeID)
        #expect(center.withdrawn == center.shown.map(\.id))
    }

    private func notifier(isEnabled: Bool = true) -> Notifier {
        Notifier(center: center, isEnabled: isEnabled)
    }
}
