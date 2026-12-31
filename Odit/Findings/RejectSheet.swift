import OditCore
import SwiftUI

struct RejectSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let finding: Finding
    @State private var reason = ""

    var body: some View {
        Form {
            Section {
                TextField("Reason", text: $reason, axis: .vertical)
                    .lineLimit(3...)
            } header: {
                VStack(alignment: .leading, spacing: Spacing.tight) {
                    Text("Reject This Finding?")
                        .font(.headline)
                    Text(verbatim: finding.title)
                }
            } footer: {
                Text("Odit will not report it again. The reason is kept with the finding.")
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
                Button("Reject", role: .destructive, action: reject)
                    .disabled(reason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }

    private func reject() {
        model.reject(finding.id, reason: reason)
        dismiss()
    }

    private func close() {
        dismiss()
    }
}

#Preview {
    RejectSheet(finding: AppModel.sample().workspace.findings(matching: .toTriage)[0])
        .environment(AppModel.sample())
}
