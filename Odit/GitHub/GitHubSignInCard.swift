import OditCore
import SwiftUI

struct GitHubSignInCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        switch model.gitHubSignIn {
        case .signedOut:
            GitHubSignedOutView()
        case .showingCode, .waitingForApproval:
            GitHubDeviceCodeView()
        case .signedIn(let method):
            GitHubSignedInView(method: method)
        }
    }
}
