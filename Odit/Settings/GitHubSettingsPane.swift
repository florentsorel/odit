import OditCore
import SwiftUI

struct GitHubSettingsPane: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            GitHubConnectionView()
            if model.gitHubSignIn.isSignedIn {
                RepositoryReloadControl()
            }
            Text("If Odit can no longer reach your organizations or repositories, sign out and sign in again. Your choices and your findings are kept.")
                .foregroundStyle(.secondary)
        }
        .fixedSize(horizontal: false, vertical: true)
        .scenePadding()
    }
}
