import Foundation
import OditCore
import Testing

struct WorkspaceChoosingTests {
    @Test func anOrganizationIsAuditedThroughItsRepositories() {
        var workspace = Fixtures.workspace()
        #expect(workspace.auditedOrganizations.map(\.id) == ["acme"])
        workspace.setIncluded(true, for: ["other/tool"])
        #expect(workspace.auditedOrganizations.map(\.id) == ["acme", "other"])
        workspace.setIncluded(false, for: ["acme/payments", "other/tool"])
        #expect(workspace.auditedOrganizations.isEmpty)
    }

    @Test func repositoryCountIgnoresTheChoices() {
        #expect(Fixtures.workspace().repositoryCount(in: "acme") == 2)
    }

    @Test func repositoriesAreListedFromTheMostRecentPush() {
        var workspace = Fixtures.workspace()
        workspace.update(from: GitHubCatalog(organizationIDs: [], repositories: [
            entry("never-pushed", pushedAt: nil),
            entry("old", pushedAt: 1),
            entry("recent", pushedAt: 2),
            entry("also-old", pushedAt: 1),
            GitHubCatalog.Entry(organizationID: "other", name: "tool", isPrivate: false),
        ]))
        #expect(workspace.repositories(in: "acme").map(\.name) == ["recent", "also-old", "old", "never-pushed"])
        #expect(workspace.repositories(in: "acme", search: "OLD").map(\.name) == ["also-old", "old"])
    }

    @Test(arguments: [
        (VisibilityFilter.all, ["internal", "internal-docs", "website"]),
        (.public, ["internal-docs", "website"]),
        (.private, ["internal"]),
    ])
    func repositoriesAreFilteredByVisibility(visibility: VisibilityFilter, expected: [String]) {
        var workspace = Fixtures.workspace()
        workspace.update(from: GitHubCatalog(organizationIDs: [], repositories: [
            GitHubCatalog.Entry(organizationID: "acme", name: "internal", isPrivate: true),
            GitHubCatalog.Entry(organizationID: "acme", name: "internal-docs", isPrivate: false),
            GitHubCatalog.Entry(organizationID: "acme", name: "website", isPrivate: false),
        ]))
        #expect(workspace.repositories(in: "acme", visibility: visibility).map(\.name) == expected)
        #expect(workspace.repositories(in: "acme", visibility: visibility, search: "internal").map(\.name)
            == expected.filter { $0.hasPrefix("internal") })
    }

    @Test func choosingInBulkOnlyTouchesTheGivenRepositories() {
        var workspace = Fixtures.workspace()
        workspace.setIncluded(true, for: ["acme/tracker"])
        #expect(workspace.auditedRepositories.map(\.id) == ["acme/payments", "acme/tracker"])
        workspace.setIncluded(false, for: ["acme/payments"])
        #expect(workspace.auditedRepositories.map(\.id) == ["acme/tracker"])
    }

    @Test func theOrganizationShownStaysWhileItExists() {
        #expect(Fixtures.workspace().organizationToShow(insteadOf: "other") == "other")
    }

    @Test(arguments: [nil, "gone"])
    func anAuditedOrganizationIsShownFirst(current: Organization.ID?) {
        var workspace = Fixtures.workspace()
        workspace.setIncluded(false, for: ["acme/payments"])
        #expect(workspace.organizationToShow(insteadOf: current) == "acme")
        workspace.setIncluded(true, for: ["other/tool"])
        #expect(workspace.organizationToShow(insteadOf: current) == "other")
        #expect(Workspace(organizations: [], repositories: [], findings: []).organizationToShow(insteadOf: current) == nil)
    }

    private func entry(_ name: String, pushedAt time: TimeInterval?) -> GitHubCatalog.Entry {
        GitHubCatalog.Entry(
            organizationID: "acme",
            name: name,
            isPrivate: false,
            lastPush: time.map(Date.init(timeIntervalSince1970:))
        )
    }
}
