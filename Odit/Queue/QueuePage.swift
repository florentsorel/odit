import OditCore
import SwiftUI

struct QueuePage: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        List {
            ForEach(Array(repositories.enumerated()), id: \.element.id) { index, repository in
                QueueRow(position: index + 1, repository: repository)
            }
            .onMove(perform: move)
        }
        .overlay {
            if repositories.isEmpty {
                ContentUnavailableView(
                    "The Queue Is Empty",
                    systemImage: "list.number",
                    description: Text("Odit then picks an automatic repository at random. To choose what comes next, add repositories from their page.")
                )
            }
        }
        .navigationTitle("Queue")
        .navigationSubtitle("Audited in this order. Drag to change it.")
    }

    private var repositories: [Repository] {
        model.workspace.queuedRepositories
    }

    private func move(from source: IndexSet, to destination: Int) {
        var ids = repositories.map(\.id)
        ids.move(fromOffsets: source, toOffset: destination)
        model.workspace.reorderQueue(ids)
    }
}
