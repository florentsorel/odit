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
                Divider()
                FindingActionButton(action: .markAsFixed, target: target)
            }
            .labelStyle(.titleAndIcon)
            .fixedSize()
            FindingActionButton(action: .reject, target: target)
        }
        Text("Odit cannot start a fix, a ticket or a remote agent yet.")
            .font(.callout)
            .foregroundStyle(.secondary)
    }

    private var target: FindingTarget {
        .finding(finding.id)
    }
}
