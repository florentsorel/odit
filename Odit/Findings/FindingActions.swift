import OditCore
import SwiftUI

struct FindingActions: View {
    let finding: Finding

    var body: some View {
        VStack(spacing: Spacing.related) {
            if finding.status != .toTriage {
                Label {
                    Text(finding.status.title)
                } icon: {
                    Image(systemName: "info.circle")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            ForEach(finding.status.availableActions, id: \.self) { action in
                if action == .fixLocally {
                    FindingActionButton(action: action, target: .finding(finding.id))
                        .buttonStyle(.borderedProminent)
                } else {
                    FindingActionButton(action: action, target: .finding(finding.id))
                }
            }
        }
        .buttonSizing(.flexible)
        .controlSize(.large)
    }
}
