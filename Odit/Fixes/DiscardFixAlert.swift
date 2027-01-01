import OditCore
import SwiftUI

struct DiscardFixAlert: ViewModifier {
    @Environment(AppModel.self) private var model
    @Binding var finding: Finding?

    func body(content: Content) -> some View {
        content.alert(
            "Discard This Fix?",
            isPresented: $finding.isPresent,
            presenting: finding
        ) { finding in
            Button("Discard Fix", role: .destructive) { model.discardFix(of: finding) }
            Button("Cancel", role: .cancel) {}
        } message: { finding in
            if finding.localFix?.pullRequest == nil {
                Text("The changes for “\(finding.title)” are deleted from this Mac, with what you added to them. The finding goes back to triage.")
            } else {
                Text("The changes for “\(finding.title)” are deleted from this Mac. The finding goes back to triage, and the pull request stays on GitHub.")
            }
        }
    }
}

extension View {
    func discardFixAlert(for finding: Binding<Finding?>) -> some View {
        modifier(DiscardFixAlert(finding: finding))
    }
}
