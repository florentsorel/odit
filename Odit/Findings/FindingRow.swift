import OditCore
import SwiftUI

struct FindingRow: View {
    let finding: Finding
    let showsRepository: Bool

    var body: some View {
        HStack(spacing: Spacing.related) {
            Text(finding.score, format: .number)
                .font(.title3)
                .monospacedDigit()
                .frame(width: Layout.scoreColumnWidth, alignment: .trailing)
                .accessibilityLabel(Text("Score \(finding.score)"))
            VStack(alignment: .leading, spacing: Spacing.tight) {
                Text(verbatim: finding.title)
                if showsRepository {
                    Text(verbatim: finding.repositoryID)
                        .foregroundStyle(.secondary)
                }
                if finding.status != .toTriage {
                    Text(finding.status.title)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            SeverityLabel(severity: finding.severity)
        }
        .padding(.vertical, Layout.rowVerticalPadding)
        .accessibilityElement(children: .combine)
    }
}
