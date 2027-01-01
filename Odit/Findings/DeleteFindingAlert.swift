import OditCore
import SwiftUI

struct DeleteFindingAlert: ViewModifier {
    @Environment(AppModel.self) private var model

    func body(content: Content) -> some View {
        @Bindable var model = model
        content.alert(
            "Delete This Finding?",
            isPresented: $model.findingPendingDeletion.isPresent,
            presenting: model.findingPendingDeletion
        ) { finding in
            Button("Delete", role: .destructive) { model.delete(finding.id) }
            Button("Cancel", role: .cancel) {}
        } message: { finding in
            Text("“\(finding.title)” will be forgotten. A later audit can report it again. To never see it again, reject it instead.")
        }
    }
}

extension View {
    func deleteFindingAlert() -> some View {
        modifier(DeleteFindingAlert())
    }
}

extension Finding? {
    fileprivate var isPresent: Bool {
        get { self != nil }
        set { if !newValue { self = nil } }
    }
}
