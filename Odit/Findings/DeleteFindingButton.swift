import SwiftUI

struct DeleteFindingButton: View {
    @Environment(AppModel.self) private var model
    let target: FindingTarget

    var body: some View {
        Button("Delete…", systemImage: "trash", role: .destructive, action: requestDeletion)
            .disabled(!isAvailable)
    }

    private var isAvailable: Bool {
        model.findingID(for: target).map { !model.busyFindingIDs.contains($0) } ?? false
    }

    private func requestDeletion() {
        model.requestDeletion(of: target)
    }
}
