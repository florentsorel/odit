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
            Text(verbatim: title)
                .foregroundStyle(.secondary)
        }
    }

    private var title: String {
        let title = String(localized: finding.hasClosedPullRequest ? "Pull request closed without a merge" : finding.status.title)
        return pullRequestNumber.map { "\(title) (#\($0))" } ?? title
    }

    private var pullRequestNumber: Int? {
        finding.status == .fixed || finding.status == .pullRequestCreated ? finding.pullRequestNumber : nil
    }
}
