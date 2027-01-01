import AppKit
import OditCore
import SwiftUI

struct GitHubDeviceCodeView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    let code: DeviceCode
    let isWaiting: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            Text("Enter this code on GitHub")
                .font(.headline)
            Text(verbatim: code.userCode)
                .font(.largeTitle)
                .monospaced()
                .textSelection(.enabled)
            HStack(spacing: Spacing.related) {
                if isWaiting {
                    ProgressView()
                        .controlSize(.small)
                    Text("Waiting for your approval on GitHub…")
                        .foregroundStyle(.secondary)
                } else {
                    Button("Copy Code and Open GitHub", action: openGitHub)
                        .buttonStyle(.borderedProminent)
                }
                Spacer()
                Button("Cancel", action: model.cancelGitHubSignIn)
            }
            .controlSize(.large)
        }
    }

    private func openGitHub() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(code.userCode, forType: .string)
        openURL(code.verificationURL)
        model.waitForGitHubApproval(of: code)
    }
}
