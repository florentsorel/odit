import OditCore
import SwiftUI

struct FindingStatusLabel: View {
    let finding: Finding

    var body: some View {
        HStack(spacing: Spacing.tight) {
            if finding.status == .fixingLocally {
                ProgressView()
                    .controlSize(.small)
                    .accessibilityHidden(true)
            }
            Text(title)
                .foregroundStyle(.secondary)
        }
    }

    private var title: LocalizedStringResource {
        finding.hasClosedPullRequest ? "Pull request closed without a merge" : finding.status.title
    }
}
