import OditCore
import Testing

struct WorkspaceTests {
    @Test func aRepositoryIsAuditedOnlyWhenIncludedInASelectedOrganization() {
        #expect(Fixtures.workspace().auditedRepositories.map(\.id) == ["acme/payments"])
    }

    @Test func selectingAnOrganizationBringsItsRepositories() {
        var workspace = Fixtures.workspace()
        workspace.organizations[1].isSelected = true
        #expect(workspace.auditedRepositories.map(\.id) == ["acme/payments", "other/tool"])
        #expect(workspace.auditedRepositories(in: "other").map(\.name) == ["tool"])
    }

    @Test func repositoryCountIgnoresTheChoices() {
        #expect(Fixtures.workspace().repositoryCount(in: "acme") == 2)
    }

    @Test func bulkSelectionOnlyTouchesTheGivenRepositories() {
        var workspace = Fixtures.workspace()
        workspace.setIncluded(true, for: workspace.selectableRepositoryIDs(matching: "track"))
        #expect(workspace.auditedRepositories.map(\.id) == ["acme/payments", "acme/tracker"])
        workspace.setIncluded(false, for: workspace.selectableRepositoryIDs(matching: ""))
        #expect(workspace.auditedRepositories.isEmpty)
        #expect(workspace.repositories.first { $0.id == "other/tool" }?.isIncluded == true)
    }

    @Test func updatingARepositoryLeavesTheOthersAlone() {
        var workspace = Fixtures.workspace()
        workspace.updateRepository(id: "acme/payments") { $0.mode = .manual }
        workspace.updateRepository(id: "acme/unknown") { $0.mode = .manual }
        #expect(workspace.repository(id: "acme/payments")?.mode == .manual)
        #expect(workspace.repository(id: "acme/tracker")?.mode == .automatic)
        #expect(workspace.repository(id: "acme/unknown") == nil)
    }

    @Test func findingsAreFilteredSearchedAndOrdered() {
        let workspace = Fixtures.workspace(findings: [
            Fixtures.finding("AUD-0001", impact: 1),
            Fixtures.finding("AUD-0002", severity: .critical, impact: 1),
            Fixtures.finding("AUD-0003", title: "Index manquant", impact: 5),
            Fixtures.finding("AUD-0004", status: .fixed),
        ])
        #expect(workspace.findings(matching: .toTriage).map(\.id) == ["AUD-0002", "AUD-0003", "AUD-0001"])
        #expect(workspace.findings(matching: .toTriage, search: "index").map(\.id) == ["AUD-0003"])
        #expect(workspace.findings(matching: .closed).map(\.id) == ["AUD-0004"])
        #expect(workspace.findings(matching: .inProgress).isEmpty)
    }

    @Test func aRepositoryShowsItsFindingsWhateverTheirStatus() {
        let workspace = Fixtures.workspace(findings: [
            Fixtures.finding("AUD-0001"),
            Fixtures.finding("AUD-0002", status: .rejected),
            Fixtures.finding("AUD-0003", repositoryID: "acme/tracker"),
        ])
        #expect(Set(workspace.findings(in: "acme/payments").map(\.id)) == ["AUD-0001", "AUD-0002"])
        #expect(workspace.triageCount(in: "acme/payments") == 1)
    }

    @Test func anActionGoesToTheRightFinding() throws {
        var workspace = Fixtures.workspace(findings: [Fixtures.finding("AUD-0001"), Fixtures.finding("AUD-0002")])
        try workspace.apply(.handToRemoteAgent, toFinding: "AUD-0002")
        #expect(workspace.finding(id: "AUD-0001")?.status == .toTriage)
        #expect(workspace.finding(id: "AUD-0002")?.status == .handedToRemoteAgent)
    }

    @Test func anActionOnAnUnknownFindingIsRefused() {
        var workspace = Fixtures.workspace()
        #expect(throws: FindingActionError.findingNotFound) {
            try workspace.apply(.fixLocally, toFinding: "AUD-9999")
        }
    }

    @Test func onlyAnAuditedRepositoryCanBeQueued() {
        var workspace = Fixtures.workspace()
        workspace.toggleQueue(for: "acme/tracker")
        workspace.toggleQueue(for: "other/tool")
        #expect(!workspace.isQueued("acme/tracker"))
        #expect(!workspace.isQueued("other/tool"))
    }

    @Test func queueingTogglesAndFollowsTheChoices() {
        var workspace = Fixtures.workspace()
        workspace.toggleQueue(for: "acme/payments")
        #expect(workspace.isQueued("acme/payments"))

        workspace.organizations[0].isSelected = false
        #expect(!workspace.isQueued("acme/payments"))
        workspace.organizations[0].isSelected = true

        workspace.toggleQueue(for: "acme/payments")
        #expect(!workspace.isQueued("acme/payments"))
    }
}
