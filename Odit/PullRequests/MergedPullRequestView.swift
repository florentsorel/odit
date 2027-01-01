import OditCore
import SwiftUI

struct MergedPullRequestView: View {
    let finding: Finding

    var body: some View {
        Label("Fixed: the pull request was merged.", systemImage: "checkmark.circle")
            .fixedSize(horizontal: false, vertical: true)
        if finding.hasWorkLeftAfterMerge {
            Text("What you changed since then is still on this Mac. Reopen the finding to review it.")
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        HStack(spacing: Spacing.related) {
            if let url = finding.mergedPullRequest {
                Link("Open Pull Request", destination: url)
                    .buttonStyle(.bordered)
            }
            FindingActionButton(action: .reopen, target: .finding(finding.id))
                .labelStyle(.titleOnly)
        }
    }
}
