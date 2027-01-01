import Foundation
import OditCore

extension AppModel {
    static func live(defaults: UserDefaults = .standard) -> AppModel {
        let choices = RepositoryChoicesStore(defaults: defaults).load()
        let model = AppModel(
            agents: SampleData.agents,
            selectedAgentID: "Claude Code",
            workspace: Workspace(
                organizations: choices.organizations,
                repositories: choices.repositories,
                findings: SampleData.findings
            ),
            gitHub: GitHubSession(store: KeychainGitHubAccountStore(service: "local.odit.Odit")),
            defaults: defaults
        )
        model.restoreGitHubSignIn()
        return model
    }
}
