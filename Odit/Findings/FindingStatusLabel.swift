import OditCore
import SwiftUI

struct FindingStatusLabel: View {
    @Environment(AppModel.self) private var model
    let finding: Finding

    var body: some View {
        HStack(spacing: Spacing.tight) {
            if finding.status == .fixingLocally {
                ProgressView()
                    .controlSize(.small)
                    .accessibilityHidden(true)
            }
            Text(verbatim: title)
            if commentCount > 0 {
                Label {
                    Text(commentCount, format: .number)
                } icon: {
                    Image(systemName: "text.bubble")
                }
                .labelStyle(.titleAndIcon)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(commentCount) review comments to answer")
            }
        }
        .foregroundStyle(.secondary)
    }

    private var commentCount: Int {
        model.unansweredThreads(of: finding).count
    }

    private var title: String {
        let title = String(localized: finding.hasClosedPullRequest ? "Pull request closed without a merge" : finding.status.title)
        return pullRequestNumber.map { "\(title) (#\($0))" } ?? title
    }

    private var pullRequestNumber: Int? {
        finding.status == .fixed || finding.status == .pullRequestCreated ? finding.pullRequestNumber : nil
    }
}
