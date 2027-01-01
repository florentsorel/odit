import OditCore
import SwiftUI

struct TokenSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var token = ""

    var body: some View {
        Form {
            Section {
                SecureField("Token", text: $token)
            } footer: {
                Text("Create a fine-grained token with read-only access to the repositories to audit. Odit keeps it in your Keychain.")
            }
        }
        .formStyle(.grouped)
        .frame(width: Layout.settingsWidth)
        .fixedSize(horizontal: false, vertical: true)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", action: close)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Use Token", action: useToken)
                    .disabled(token.isEmpty)
            }
        }
    }

    private func useToken() {
        model.signIn(with: .token(token.trimmingCharacters(in: .whitespacesAndNewlines)))
        dismiss()
    }

    private func close() {
        dismiss()
    }
}
