import OditCore
import Testing

struct FindingActionTests {
    /// A finding that an agent is fixing is left when the agent ends or is stopped.
    private static let restingStatuses = FindingStatus.allCases.filter { $0 != .fixingLocally }

    @Test(arguments: restingStatuses)
    func everyStatusCanBeLeft(status: FindingStatus) {
        #expect(!status.availableActions.isEmpty)
    }

    @Test(arguments: FindingStatus.allCases)
    func anAvailableActionNeverLeadsBackToTheSameStatus(status: FindingStatus) {
        for action in status.availableActions {
            #expect(action.resultingStatus != status)
        }
    }

    @Test(arguments: FindingAction.allCases)
    func everyActionIsOfferedSomewhere(action: FindingAction) {
        #expect(FindingStatus.allCases.contains { $0.availableActions.contains(action) })
    }

    @Test func fixingIsTheFirstChoiceAtTriage() {
        #expect(FindingStatus.toTriage.availableActions.first == .fixLocally)
    }

    @Test(arguments: restingStatuses)
    func everyStatusHasAnActionTheAppCanDo(status: FindingStatus) {
        #expect(status.availableActions.contains { $0.isSupported })
    }

    @Test func applyingAnActionChangesTheStatus() throws {
        var finding = Fixtures.finding()
        try finding.apply(.createTicket)
        #expect(finding.status == .ticketCreated)
    }

    @Test func anUnavailableActionIsRefused() {
        var finding = Fixtures.finding(status: .fixed)
        #expect(throws: FindingActionError.notAvailable) {
            try finding.apply(.createTicket)
        }
        #expect(finding.status == .fixed)
    }

    @Test(arguments: ["", "   ", "\n"])
    func rejectingNeedsAReason(reason: String) {
        var finding = Fixtures.finding()
        #expect(throws: FindingActionError.missingReason) {
            try finding.apply(.reject, reason: reason)
        }
        #expect(finding.status == .toTriage)
    }

    @Test func rejectingKeepsTheTrimmedReason() throws {
        var finding = Fixtures.finding()
        try finding.apply(.reject, reason: "  Choix voulu \n")
        #expect(finding.status == .rejected)
        #expect(finding.rejectionReason == "Choix voulu")
    }

    @Test func movingBackToTriageForgetsTheReason() throws {
        var finding = Fixtures.finding()
        try finding.apply(.reject, reason: "Choix voulu")
        try finding.apply(.moveBackToTriage)
        #expect(finding.status == .toTriage)
        #expect(finding.rejectionReason.isEmpty)
    }
}
