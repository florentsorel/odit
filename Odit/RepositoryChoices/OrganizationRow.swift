import OditCore
import SwiftUI

struct OrganizationRow: View {
    let organization: Organization
    let auditedCount: Int
    let repositoryCount: Int

    var body: some View {
        HStack(spacing: Spacing.related) {
            Text(verbatim: organization.id)
                .lineLimit(1)
                .truncationMode(.middle)
            Spacer()
            Text("\(auditedCount) of \(repositoryCount)")
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .accessibilityLabel("Audited: \(auditedCount) of \(repositoryCount)")
        }
        .padding(.vertical, Spacing.tight)
    }
}
