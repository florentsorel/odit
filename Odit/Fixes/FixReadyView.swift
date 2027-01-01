import OditCore
import SwiftUI

struct FixReadyView: View {
    @Environment(\.openWindow) private var openWindow
    let finding: Finding

    var body: some View {
        Label("A fix is ready on this Mac. Nothing was sent to GitHub.", systemImage: "checkmark.circle")
            .fixedSize(horizontal: false, vertical: true)
        HStack(spacing: Spacing.related) {
            Button("Review Fix", action: review)
                .buttonStyle(.borderedProminent)
            FindingActionButton(action: .discardFix, target: .finding(finding.id))
                .labelStyle(.titleOnly)
        }
    }

    private func review() {
        openWindow(id: WindowID.fix, value: finding.id)
    }
}
