import SwiftUI

struct RepositoryQueueControl: View {
    @Environment(AppModel.self) private var model
    let target: RepositoryTarget

    var body: some View {
        HStack(spacing: Spacing.related) {
            Text(isQueued ? "Queued for the next audit" : "Not queued")
            Button(action: toggleQueue) {
                Text(isQueued ? "Cancel" : "Audit Next")
            }
        }
    }

    private var isQueued: Bool {
        model.isQueued(target)
    }

    private func toggleQueue() {
        model.toggleQueue(for: target)
    }
}
