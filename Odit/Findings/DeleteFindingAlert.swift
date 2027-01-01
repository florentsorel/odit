import OditCore
import SwiftUI

struct DeleteFindingAlert: ViewModifier {
    @Environment(AppModel.self) private var model

    func body(content: Content) -> some View {
        @Bindable var model = model
        content.alert(
            title,
            isPresented: $model.findingsPendingDeletion.isPresent,
            presenting: model.findingsPendingDeletion
        ) { findings in
            Button("Delete", role: .destructive) { model.delete(findings) }
            Button("Cancel", role: .cancel) {}
        } message: { findings in
            message(for: findings)
        }
    }

    private var title: LocalizedStringKey {
        let count = model.findingsPendingDeletion.count
        return count > 1 ? "Delete \(count) Findings?" : "Delete This Finding?"
    }

    private func message(for findings: [Finding]) -> Text {
        guard findings.count == 1, let finding = findings.first else {
            return Text("They will be forgotten, and the reasons of the rejected ones with them. A later audit can report them again.")
        }
        return finding.status == .rejected
            ? Text("“\(finding.title)” will be forgotten, with the reason of its rejection. A later audit can report it again.")
            : Text("“\(finding.title)” will be forgotten. A later audit can report it again. To never see it again, reject it instead.")
    }
}

extension View {
    func deleteFindingAlert() -> some View {
        modifier(DeleteFindingAlert())
    }
}
