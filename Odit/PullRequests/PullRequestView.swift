import OditCore
import SwiftUI

struct PullRequestView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openWindow) private var openWindow
    let finding: Finding

    var body: some View {
        Group {
            if finding.hasClosedPullRequest {
                Label("The pull request was closed without a merge. Discard the fix to write another one.", systemImage: "xmark.circle")
            } else {
                Label("The pull request of this fix is on GitHub. Once it is merged, the finding closes by itself.", systemImage: "arrow.triangle.pull")
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        if !finding.hasClosedPullRequest {
            ReviewsNotice(finding: finding)
        }
        HStack(spacing: Spacing.related) {
            if let url = finding.localFix?.pullRequest {
                Button("Open Pull Request") { model.openPullRequest(at: url) }
                    .buttonStyle(.borderedProminent)
            }
            Button("Review Fix", action: review)
        }
        if finding.hasClosedPullRequest {
            FindingActionButton(action: .discardFix, target: .finding(finding.id))
                .labelStyle(.titleOnly)
        }
    }

    private func review() {
        openWindow(id: WindowID.fix, value: finding.id)
    }
}
