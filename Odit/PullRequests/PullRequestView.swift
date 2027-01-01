import OditCore
import SwiftUI

struct PullRequestView: View {
    @Environment(\.openWindow) private var openWindow
    let finding: Finding

    var body: some View {
        Label("The pull request of this fix is on GitHub.", systemImage: "arrow.triangle.pull")
            .fixedSize(horizontal: false, vertical: true)
        HStack(spacing: Spacing.related) {
            if let url = finding.localFix?.pullRequest {
                Link("Open Pull Request", destination: url)
                    .buttonStyle(.borderedProminent)
            }
            Button("Review Fix", action: review)
        }
        FindingActionButton(action: .markAsFixed, target: .finding(finding.id))
            .labelStyle(.titleOnly)
    }

    private func review() {
        openWindow(id: WindowID.fix, value: finding.id)
    }
}
