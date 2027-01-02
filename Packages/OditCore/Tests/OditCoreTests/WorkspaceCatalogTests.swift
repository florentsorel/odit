import Foundation
import OditCore
import Testing

struct WorkspaceCatalogTests {
    private static let lastPush = Date(timeIntervalSince1970: 1_750_000_000)
    private let catalog = GitHubCatalog(
        organizationIDs: ["acme", "new-org"],
        repositories: [
            GitHubCatalog.Entry(organizationID: "acme", name: "payments", isPrivate: true, lastPush: Self.lastPush),
            GitHubCatalog.Entry(organizationID: "acme", name: "brand-new", isPrivate: false),
        ]
    )

    @Test func choicesAlreadyMadeAreKept() {
        var workspace = Fixtures.workspace()
        workspace.updateRepository(id: "acme/payments") { $0.mode = .manual }
        workspace.update(from: catalog)
        #expect(workspace.repository(id: "acme/payments")?.mode == .manual)
        #expect(workspace.auditedRepositories.map(\.id) == ["acme/payments"])
    }

    @Test func privacyFollowsGitHubEvenForAKnownRepository() {
        var workspace = Fixtures.workspace()
        #expect(workspace.repository(id: "acme/payments")?.isPrivate == false)
        workspace.update(from: catalog)
        #expect(workspace.repository(id: "acme/payments")?.isPrivate == true)
        #expect(workspace.repository(id: "acme/brand-new")?.isPrivate == false)
    }

    @Test func lastPushFollowsGitHub() {
        var workspace = Fixtures.workspace()
        workspace.update(from: catalog)
        #expect(workspace.repository(id: "acme/payments")?.lastPush == Self.lastPush)
        #expect(workspace.repository(id: "acme/brand-new")?.lastPush == nil)
    }

    @Test func whatIsNewIsNotChosen() {
        var workspace = Fixtures.workspace()
        workspace.update(from: catalog)
        #expect(workspace.organizations.map(\.id) == ["acme", "new-org"])
        #expect(workspace.repository(id: "acme/brand-new")?.isIncluded == false)
    }

    @Test func whatIsGoneFromGitHubIsRemoved() {
        var workspace = Fixtures.workspace()
        workspace.update(from: catalog)
        #expect(workspace.repository(id: "acme/tracker") == nil)
        #expect(workspace.repositoryCount(in: "other") == 0)
    }

    @Test func whatComesBackOnGitHubKeepsItsChoices() throws {
        var workspace = Fixtures.workspace()
        workspace.updateRepository(id: "acme/payments") {
            $0.isPriority = true
            $0.setTuning(AgentTuning(model: "opus"), of: "Claude Code")
        }
        workspace.toggleQueue(for: "acme/payments")
        for _ in 1...2 {
            workspace.update(from: GitHubCatalog(organizationIDs: [], repositories: []))
            #expect(workspace.repositories.isEmpty)
            #expect(!workspace.hasNextRepository)
            let data = try JSONEncoder().encode(workspace.choices)
            workspace = try Workspace(choices: JSONDecoder().decode(RepositoryChoices.self, from: data), history: AuditHistory())
        }
        workspace.update(from: catalog)
        let repository = workspace.repository(id: "acme/payments")
        #expect(repository?.isIncluded == true)
        #expect(repository?.isPriority == true)
        #expect(repository?.tuning(of: "Claude Code").model == "opus")
        #expect(workspace.isQueued("acme/payments"))
        #expect(workspace.auditedRepositories.map(\.id) == ["acme/payments"])
    }

    @Test func aRepositoryThatIsNotAuditedAnymoreKeepsItsChoicesToo() {
        var workspace = Fixtures.workspace()
        workspace.updateRepository(id: "acme/payments") {
            $0.isIncluded = false
            $0.mode = .manual
        }
        workspace.update(from: GitHubCatalog(organizationIDs: [], repositories: []))
        workspace.update(from: catalog)
        #expect(workspace.repository(id: "acme/payments")?.mode == .manual)
        #expect(workspace.auditedRepositories.isEmpty)
    }

    @Test func aHiddenRepositoryStaysInAQueueThatIsReordered() {
        var workspace = Fixtures.workspace()
        workspace.toggleQueue(for: "acme/payments")
        workspace.reorderQueue([])
        #expect(workspace.isQueued("acme/payments"))
    }

    @Test func choicesSurviveARoundTrip() throws {
        var workspace = Fixtures.workspace()
        workspace.toggleQueue(for: "acme/payments")
        let data = try JSONEncoder().encode(workspace.choices)
        let restored = try Workspace(choices: JSONDecoder().decode(RepositoryChoices.self, from: data), history: AuditHistory())
        #expect(restored == workspace)
        #expect(restored.isQueued("acme/payments"))
    }

    @Test func choicesSavedWithASelectedOrganizationStillLoad() throws {
        let saved = Data(#"{"organizations":[{"id":"acme","isSelected":true}],"repositories":[]}"#.utf8)
        #expect(try JSONDecoder().decode(RepositoryChoices.self, from: saved).organizations == [Organization(id: "acme")])
    }

    @Test func choicesSavedBeforeTheQueueStillLoad() throws {
        let saved = Data(#"{"organizations":[],"repositories":[]}"#.utf8)
        let choices = try JSONDecoder().decode(RepositoryChoices.self, from: saved)
        #expect(choices.queuedRepositoryIDs.isEmpty)
        #expect(choices.hiddenRepositories.isEmpty)
    }
}
