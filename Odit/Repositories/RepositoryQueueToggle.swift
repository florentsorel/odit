import SwiftUI

struct RepositoryQueueToggle: View {
    @Environment(AppModel.self) private var model
    let target: RepositoryTarget

    var body: some View {
        Toggle(isOn: isQueued) {
            if model.isQueued(target) {
                Label("Queued", systemImage: "checkmark")
            } else {
                Label("Audit Next", systemImage: "arrow.up.to.line")
            }
        }
        .toggleStyle(.button)
        .fixedSize()
        .help(model.isQueued(target) ? "Queued for the next audit" : "Put this repository first for the next audit")
    }

    private var isQueued: Binding<Bool> {
        Binding {
            model.isQueued(target)
        } set: { _ in
            model.toggleQueue(for: target)
        }
    }
}
