import Foundation
import OditCore
import Testing

struct WorkspaceCatalogTests {
    private let catalog = GitHubCatalog(
        organizationIDs: ["acme", "new-org"],
        repositories: [
            GitHubCatalog.Entry(organizationID: "acme", name: "payments"),
            GitHubCatalog.Entry(organizationID: "acme", name: "brand-new"),
        ]
    )

    @Test func choicesAlreadyMadeAreKept() {
        var workspace = Fixtures.workspace()
        workspace.updateRepository(id: "acme/payments") { $0.mode = .manual }
        workspace.update(from: catalog)
        #expect(workspace.repository(id: "acme/payments")?.mode == .manual)
        #expect(workspace.auditedRepositories.map(\.id) == ["acme/payments"])
    }

    @Test func whatIsNewIsNotChosen() {
        var workspace = Fixtures.workspace()
        workspace.update(from: catalog)
        #expect(workspace.organizations.map(\.id) == ["acme", "new-org"])
        #expect(workspace.organizations.map(\.isSelected) == [true, false])
        #expect(workspace.repository(id: "acme/brand-new")?.isIncluded == false)
    }

    @Test func whatIsGoneFromGitHubIsRemoved() {
        var workspace = Fixtures.workspace()
        workspace.update(from: catalog)
        #expect(workspace.repository(id: "acme/tracker") == nil)
        #expect(workspace.repositoryCount(in: "other") == 0)
    }

    @Test func choicesSurviveARoundTrip() throws {
        var workspace = Fixtures.workspace()
        workspace.toggleQueue(for: "acme/payments")
        let data = try JSONEncoder().encode(workspace.choices)
        let restored = try Workspace(choices: JSONDecoder().decode(RepositoryChoices.self, from: data), findings: [])
        #expect(restored == workspace)
        #expect(restored.isQueued("acme/payments"))
    }

    @Test func choicesSavedBeforeTheQueueStillLoad() throws {
        let saved = Data(#"{"organizations":[],"repositories":[]}"#.utf8)
        #expect(try JSONDecoder().decode(RepositoryChoices.self, from: saved).queuedRepositoryIDs.isEmpty)
    }
}
