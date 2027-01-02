import OditCore
import SwiftUI

struct FailedAuditRow: View {
    let audit: FailedAudit

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.tight) {
            LabeledContent {
                Label {
                    Text("Not finished")
                } icon: {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                }
            } label: {
                Text(audit.date, format: .dateTime.day().month().year().hour().minute())
            }
            Text(audit.error.message)
                .fixedSize(horizontal: false, vertical: true)
            if let details = audit.error.details {
                Text(verbatim: details)
                    .lineLimit(4)
                    .textSelection(.enabled)
                    .help(Text(verbatim: details))
            }
            Text(verbatim: audit.agentID)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }
}
