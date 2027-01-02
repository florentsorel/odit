import Foundation
import OditCore

extension AppModel {
    static func sample(gitHubSignIn: GitHubSignIn = .signedIn(login: "octocat", method: .browser)) -> AppModel {
        let model = AppModel(
            agents: SampleData.agents,
            selectedAgentID: "Claude Code",
            workspace: Workspace(
                organizations: SampleData.organizations,
                repositories: SampleData.repositories,
                findings: SampleData.findings
            ),
            gitHub: GitHubSession(store: KeychainGitHubAccountStore(service: "local.odit.Odit.preview")),
            gitHubSignIn: gitHubSignIn,
            fixFolders: FixFolders(root: FileManager.default.temporaryDirectory.appending(path: "Odit Preview")),
            defaults: UserDefaults(suiteName: "local.odit.Odit.preview") ?? .standard
        )
        model.isSetUp = true
        return model
    }
}
