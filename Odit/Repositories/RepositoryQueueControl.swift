import SwiftUI

struct RepositoryQueueControl: View {
    @Environment(AppModel.self) private var model
    let target: RepositoryTarget

    var body: some View {
        Button(action: toggleQueue) {
            Text(model.isQueued(target) ? "Remove from Queue" : "Add to Queue")
                .padding(.horizontal, Spacing.related)
        }
        .fixedSize()
        .help("Odit audits the queue first, in the order you fill it.")
    }

    private func toggleQueue() {
        model.toggleQueue(for: target)
    }
}
