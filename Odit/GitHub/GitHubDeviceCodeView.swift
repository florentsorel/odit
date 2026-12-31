import OditCore
import SwiftUI

struct GitHubDeviceCodeView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            Text("Enter this code on GitHub")
                .font(.headline)
            Text(verbatim: model.deviceCode)
                .font(.largeTitle)
                .monospaced()
                .textSelection(.enabled)
            HStack(spacing: Spacing.related) {
                if model.gitHubSignIn == .waitingForApproval {
                    ProgressView()
                        .controlSize(.small)
                    Text("Waiting for your approval on GitHub…")
                        .foregroundStyle(.secondary)
                } else {
                    Button("Copy Code and Open GitHub", action: model.openGitHubForApproval)
                        .buttonStyle(.borderedProminent)
                }
                Spacer()
                Button("Cancel", action: model.signOutOfGitHub)
            }
            .controlSize(.large)
        }
    }
}
