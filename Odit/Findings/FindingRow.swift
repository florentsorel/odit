import OditCore
import SwiftUI

struct FindingRow: View {
    let finding: Finding
    let showsRepository: Bool

    var body: some View {
        HStack(spacing: Spacing.related) {
            FindingScoreBadge(score: finding.score)
            VStack(alignment: .leading, spacing: Spacing.tight) {
                Text(verbatim: finding.title)
                if showsRepository {
                    Text(verbatim: finding.repositoryID)
                        .foregroundStyle(.secondary)
                }
                if finding.status != .toTriage {
                    FindingStatusLabel(status: finding.status)
                }
            }
            Spacer()
            SeverityLabel(severity: finding.severity)
        }
        .padding(.vertical, Layout.rowVerticalPadding)
        .fullWidthSeparator()
        .accessibilityElement(children: .combine)
    }
}
