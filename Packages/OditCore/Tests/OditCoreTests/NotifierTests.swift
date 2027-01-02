import OditCore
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

    private func notifier(isEnabled: Bool = true) -> Notifier {
        Notifier(center: center, isEnabled: isEnabled)
    }
}
