import OditCore
import SwiftUI

struct FindingHeader: View {
    let finding: Finding

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.tight) {
            Text(verbatim: finding.id)
                .foregroundStyle(.secondary)
            Text(verbatim: finding.title)
                .font(.title2)
                .bold()
            Text(verbatim: finding.repositoryID)
                .foregroundStyle(.secondary)
            HStack(spacing: Spacing.group) {
                SeverityLabel(severity: finding.severity)
                Text(finding.category.title)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, Spacing.related)
        }
    }
}
