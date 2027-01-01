import SwiftUI

struct GitHubConnectingView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(spacing: Spacing.related) {
            ProgressView()
                .controlSize(.small)
            Text("Connecting to GitHub…")
                .foregroundStyle(.secondary)
            Spacer()
            Button("Cancel", action: model.cancelGitHubSignIn)
        }
    }
}
