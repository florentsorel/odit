import Foundation
import OditCore
import os

extension AppModel {
    static func live(defaults: UserDefaults = .standard) -> AppModel {
        let choices = defaults.value(RepositoryChoices.self, forKey: DefaultsKey.repositoryChoices)
        let historyStore = FileAuditHistoryStore(file: historyFile)
        let workspace = Workspace(choices: choices ?? RepositoryChoices(), history: history(from: historyStore))
        let noticeCenter = MacNoticeCenter()
        let model = AppModel(
            agents: [],
            selectedAgentID: defaults.string(forKey: DefaultsKey.selectedAgentID) ?? "",
            workspace: workspace,
            gitHub: GitHubSession(store: KeychainGitHubAccountStore(service: "local.odit.Odit")),
            historyStore: historyStore,
            fixFolders: FixFolders(root: URL.homeDirectory.appending(path: ".odit")),
            noticeCenter: noticeCenter,
            defaults: defaults
        )
        model.followNotices(in: noticeCenter)
        model.workspace.cancelInterruptedFixes()
        model.keepAgentsUpToDate()
        model.restoreGitHubSignIn()
        model.stopRunsWhenQuitting()
        model.followPullRequests()
        model.startAutomaticAudits()
        model.forgetEmptyAnswers()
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
