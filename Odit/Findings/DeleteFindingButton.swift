import SwiftUI

struct DeleteFindingButton: View {
    @Environment(AppModel.self) private var model
    let target: FindingTarget

    var body: some View {
        Button("Delete…", systemImage: "trash", role: .destructive, action: requestDeletion)
            .disabled(!isAvailable)
    }

    private var isAvailable: Bool {
        model.canDelete(model.findingIDs(for: target))
    }

    private func requestDeletion() {
        model.requestDeletion(of: target)
    }
}
