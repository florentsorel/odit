import OditCore
import SwiftUI

struct GitHubConnectionView: View {
    @Environment(AppModel.self) private var model
    @State private var isShowingTokenSheet = false

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            GroupBox {
                GitHubSignInCard()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Spacing.group)
            }
            if let error = model.gitHubError {
                GitHubErrorLabel(error: error)
            }
            if !model.gitHubSignIn.isSignedIn {
                HStack(spacing: Spacing.related) {
                    Button("Use the GitHub CLI Account", action: useCommandLineAccount)
                    Button("Use a Token…", action: showTokenSheet)
                }
            }
        }
        .sheet(isPresented: $isShowingTokenSheet) {
            TokenSheet()
        }
    }

    private func useCommandLineAccount() {
        model.signIn(with: .commandLine)
    }

    private func showTokenSheet() {
        isShowingTokenSheet = true
    }
}
