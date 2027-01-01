import Foundation
import OditCore

extension AppModel {
    static func live(defaults: UserDefaults = .standard) -> AppModel {
        let choices = defaults.value(RepositoryChoices.self, forKey: DefaultsKey.repositoryChoices)
        let model = AppModel(
            agents: [],
            selectedAgentID: defaults.string(forKey: DefaultsKey.selectedAgentID) ?? "",
            workspace: Workspace(choices: choices ?? RepositoryChoices(), findings: SampleData.findings),
            gitHub: GitHubSession(store: KeychainGitHubAccountStore(service: "local.odit.Odit")),
            defaults: defaults
        )
        model.keepAgentsUpToDate()
        model.restoreGitHubSignIn()
        return model
    }
}
