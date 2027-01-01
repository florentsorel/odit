import OditCore
import SwiftUI

struct QueueSidebarRow: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Label("Queue", systemImage: "list.number")
            .badge(model.workspace.queuedRepositories.count)
    }
}
