import OditCore
import SwiftUI

struct FindingTriageActions: View {
    let finding: Finding

    var body: some View {
        FindingFixControl(finding: finding)
        HStack(spacing: Spacing.related) {
            Menu("Other Actions") {
                FindingActionButton(action: .createTicket, target: target)
                FindingActionButton(action: .handToRemoteAgent, target: target)
            }
            .labelStyle(.titleAndIcon)
            .fixedSize()
            FindingActionButton(action: .reject, target: target)
        }
    }

    private var target: FindingTarget {
        .finding(finding.id)
    }
}
