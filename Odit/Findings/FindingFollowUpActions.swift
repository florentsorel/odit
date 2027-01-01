import OditCore
import SwiftUI

struct FindingFollowUpActions: View {
    let finding: Finding

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.related) {
                buttons
            }
            VStack(alignment: .leading, spacing: Spacing.related) {
                buttons
            }
        }
    }

    private var buttons: some View {
        ForEach(finding.status.availableActions, id: \.self) { action in
            FindingActionButton(action: action, target: .finding(finding.id))
        }
    }
}
