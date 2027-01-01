import OditCore
import SwiftUI

struct PastAuditRow: View {
    private static let shortCommitLength = 7

    let audit: AuditRecord

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.tight) {
            LabeledContent {
                Text("\(audit.findingCount) new findings")
            } label: {
                Text(audit.date, format: .dateTime.day().month().year().hour().minute())
            }
            Text(verbatim: audit.summary)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
            Text(verbatim: origin)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }

    private var origin: String {
        [audit.model ?? audit.agentID, String(audit.commit.prefix(Self.shortCommitLength))].joined(separator: " · ")
    }
}
