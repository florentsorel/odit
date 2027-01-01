import Foundation
import OditCore
import os

extension AppModel {
    static func live(defaults: UserDefaults = .standard) -> AppModel {
        let choices = defaults.value(RepositoryChoices.self, forKey: DefaultsKey.repositoryChoices)
        let historyStore = FileAuditHistoryStore(file: historyFile)
        let model = AppModel(
            agents: [],
            selectedAgentID: defaults.string(forKey: DefaultsKey.selectedAgentID) ?? "",
            workspace: Workspace(choices: choices ?? RepositoryChoices(), history: history(from: historyStore)),
            gitHub: GitHubSession(store: KeychainGitHubAccountStore(service: "local.odit.Odit")),
            historyStore: historyStore,
            defaults: defaults
        )
        model.keepAgentsUpToDate()
        model.restoreGitHubSignIn()
        model.stopAuditWhenQuitting()
        return model
    }

    private static var historyFile: URL {
        URL.applicationSupportDirectory
            .appending(path: Bundle.main.bundleIdentifier ?? "Odit")
            .appending(path: "history.json")
    }

    private static func history(from store: FileAuditHistoryStore) -> AuditHistory {
        do {
            return try store.load()
        } catch {
            Logger(subsystem: "local.odit.Odit", category: "findings")
                .error("The saved findings cannot be read and were kept aside: \(String(describing: error))")
            return AuditHistory()
        }
    }
}
