import OditCore
import SwiftUI

struct GitHubConnectionView: View {
    @Environment(AppModel.self) private var model
    @State private var isShowingTokenSheet = false

    var body: some View {
        VStack(alignment: .leading) {
            GroupBox {
                GitHubSignInCard()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            if !model.gitHubSignIn.isSignedIn {
                HStack {
                    Button("Use the GitHub CLI Account", action: useCommandLineAccount)
                    Button("Use a Token…", action: showTokenSheet)
                }
                .padding(.top)
            }
        }
        .sheet(isPresented: $isShowingTokenSheet) {
            TokenSheet()
        }
    }

    private func useCommandLineAccount() {
        model.signInToGitHub(with: .commandLine)
    }

    private func showTokenSheet() {
        isShowingTokenSheet = true
    }
}
