import OditCore
import SwiftUI

struct DetailColumn: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        switch model.sidebarSelection {
        case .findings(let filter):
            FindingsPage(filter: filter)
                .id(filter)
        case .queue:
            QueuePage()
        case .allRepositories:
            RepositoriesPage()
        case .repository(let id):
            if let repository = model.workspace.repository(id: id) {
                RepositoryPage(repository: repository)
                    .id(id)
            } else {
                ContentUnavailableView("Repository Not Found", systemImage: "questionmark.folder")
            }
        case nil:
            ContentUnavailableView("Nothing Selected", systemImage: "sidebar.left")
        }
    }
}
