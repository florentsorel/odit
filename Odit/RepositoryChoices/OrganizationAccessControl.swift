import AppKit
import OditCore
import SwiftUI

struct OrganizationAccessControl: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @State private var hasOpenedGitHub = false

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.related) {
            if isSignedInWithBrowser {
                Text("An organization is missing? GitHub hides it until it gives Odit access.")
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: Spacing.related) {
                if isSignedInWithBrowser {
                    Button("Give Access on GitHub…", action: openGitHub)
                }
                if model.gitHubSignIn.isSignedIn {
                    RepositoryReloadControl()
                } else {
                    OpenSettingsButton(title: "Reconnect…", tab: .gitHub)
                }
            }
            if let error = model.gitHubError {
                GitHubErrorLabel(error: error)
            }
        }
        .task(reloadOnReturn)
    }

    private var isSignedInWithBrowser: Bool {
        if case .signedIn(_, .browser) = model.gitHubSignIn { true } else { false }
    }

    private func openGitHub() {
        guard let page = URL(string: GitHubOAuthApp.accessPage) else { return }
        hasOpenedGitHub = true
        openURL(page)
    }

    private func reloadOnReturn() async {
        let returns = NotificationCenter.default.notifications(named: NSApplication.didBecomeActiveNotification)
        for await _ in returns.map({ _ in }) where hasOpenedGitHub {
            hasOpenedGitHub = false
            model.reloadRepositories()
        }
    }
}
