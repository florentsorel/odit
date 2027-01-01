import SwiftUI

struct GitHubCommandLineLabel: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        if model.isGitHubCommandLineInstalled {
            Label("Opening a pull request also needs the GitHub CLI. Odit found it on this Mac.", systemImage: "checkmark.circle")
                .foregroundStyle(.secondary)
        } else {
            Label("Opening a pull request also needs the GitHub CLI, which is not installed on this Mac.", systemImage: "exclamationmark.triangle")
                .foregroundStyle(.secondary)
        }
    }
}
