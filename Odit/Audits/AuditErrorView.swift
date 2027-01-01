import OditCore
import SwiftUI

struct AuditErrorView: View {
    @Environment(AppModel.self) private var model
    let error: AuditError

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.tight) {
            Label {
                Text(error.message)
            } icon: {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
            }
            if let details = error.details {
                Text(verbatim: details)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(4)
                    .help(Text(verbatim: details))
            }
            Button("Dismiss", action: dismiss)
        }
    }

    private func dismiss() {
        model.auditError = nil
    }
}
