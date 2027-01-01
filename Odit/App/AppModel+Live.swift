import Foundation
import OditCore

extension AppModel {
    static func live(defaults: UserDefaults = .standard) -> AppModel {
        let choices = RepositoryChoicesStore(defaults: defaults).load()
        let model = AppModel(
            agents: [],
            selectedAgentID: defaults.string(forKey: DefaultsKey.selectedAgentID) ?? "",
            workspace: Workspace(
                organizations: choices.organizations,
                repositories: choices.repositories,
                findings: SampleData.findings
            ),
            gitHub: GitHubSession(store: KeychainGitHubAccountStore(service: "local.odit.Odit")),
            defaults: defaults
        )
        model.keepAgentsUpToDate()
        model.restoreGitHubSignIn()
        return model
    }
}
