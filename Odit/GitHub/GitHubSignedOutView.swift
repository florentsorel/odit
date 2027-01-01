import SwiftUI

struct GitHubSignedOutView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            VStack(alignment: .leading, spacing: Spacing.tight) {
                Text("Sign in from your browser")
                    .font(.headline)
                Text("GitHub shows what Odit can access before you approve. If an organization restricts third-party apps, one of its owners approves Odit once.")
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button("Sign In with GitHub", action: model.signInWithBrowser)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
        }
    }
}
