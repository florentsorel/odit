import Foundation
import OditCore

extension AppModel {
    static func sample(isSignedInToGitHub: Bool = true, defaults: UserDefaults = .standard) -> AppModel {
        let model = AppModel(
            accountName: "octocat",
            deviceCode: "WDJB-MJHT",
            agents: SampleData.agents,
            selectedAgentID: "Claude Code",
            workspace: Workspace(
                organizations: SampleData.organizations,
                repositories: SampleData.repositories,
                findings: SampleData.findings
            ),
            defaults: defaults
        )
        if isSignedInToGitHub {
            model.signInToGitHub(with: .browser)
        }
        return model
    }
}
