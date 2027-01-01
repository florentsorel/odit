import SwiftUI

struct QueueButton: View {
    @Environment(AppModel.self) private var model
    let target: RepositoryTarget

    var body: some View {
        Button(action: toggleQueue) {
            Text(model.isQueued(target) ? "Remove from Queue" : "Add to Queue")
        }
    }

    private func toggleQueue() {
        model.toggleQueue(for: target)
    }
}
