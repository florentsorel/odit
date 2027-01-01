import OditCore
import SwiftUI

struct GitHubSignedInView: View {
    @Environment(AppModel.self) private var model
    let login: String
    let method: GitHubSignInMethod

    var body: some View {
        HStack(spacing: Spacing.related) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title)
                .foregroundStyle(.green)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.tight) {
                Text("Signed in as \(login)")
                    .font(.headline)
                Text(method.title)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("Sign Out", action: model.signOutOfGitHub)
        }
    }
}
