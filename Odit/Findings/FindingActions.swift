import OditCore
import SwiftUI

struct FindingActions: View {
    @Environment(AppModel.self) private var model
    let finding: Finding

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.related) {
            switch finding.status {
            case .toTriage:
                FindingTriageActions(finding: finding)
                    .labelStyle(.titleOnly)
            case .fixingLocally:
                if let run = model.currentFix {
                    FixProgressView(run: run)
                }
            case .fixReady:
                FixReadyView(finding: finding)
            case .pullRequestCreated:
                PullRequestView(finding: finding)
            case .fixed where finding.mergedPullRequest != nil:
                MergedPullRequestView(finding: finding)
            default:
                Label {
                    Text(finding.status.title)
                } icon: {
                    Image(systemName: "info.circle")
                }
                FindingFollowUpActions(finding: finding)
                    .labelStyle(.titleOnly)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
