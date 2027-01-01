import SwiftUI

struct RepositoryQueueToggle: View {
    @Environment(AppModel.self) private var model
    let target: RepositoryTarget

    var body: some View {
        Toggle(isOn: isQueued) {
            if let position = model.queuePosition(of: target) {
                Text("No. \(position) in Queue")
            } else {
                Text("Add to Queue")
            }
        }
        .toggleStyle(.button)
        .fixedSize()
        .help(isQueued.wrappedValue ? "Click to remove it from the queue." : "Odit audits the queue first, in the order you fill it.")
    }

    private var isQueued: Binding<Bool> {
        Binding {
            model.isQueued(target)
        } set: { _ in
            model.toggleQueue(for: target)
        }
    }
}
