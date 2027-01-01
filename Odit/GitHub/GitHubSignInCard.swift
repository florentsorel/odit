import OditCore
import SwiftUI

struct GitHubSignInCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        switch model.gitHubSignIn {
        case .signedOut:
            GitHubSignedOutView()
        case .connecting:
            GitHubConnectingView()
        case .showingCode(let code):
            GitHubDeviceCodeView(code: code, isWaiting: false)
        case .waitingForApproval(let code):
            GitHubDeviceCodeView(code: code, isWaiting: true)
        case .signedIn(let login, let method):
            GitHubSignedInView(login: login, method: method)
        }
    }
}
