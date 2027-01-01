import SwiftUI

struct DeleteFindingButton: View {
    @Environment(AppModel.self) private var model
    let target: FindingTarget

    var body: some View {
        Button("Delete…", systemImage: "trash", role: .destructive, action: requestDeletion)
            .disabled(model.findingID(for: target) == nil)
    }

    private func requestDeletion() {
        model.requestDeletion(of: target)
    }
}
