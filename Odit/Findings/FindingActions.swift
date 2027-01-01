import OditCore
import SwiftUI

struct FindingActions: View {
    let finding: Finding

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.related) {
            if finding.status == .toTriage {
                FindingTriageActions(finding: finding)
                    .labelStyle(.titleOnly)
            } else {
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
