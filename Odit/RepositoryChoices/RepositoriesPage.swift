import OditCore
import SwiftUI

struct RepositoriesPage: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        RepositoryChooser()
            .navigationTitle("All Repositories")
            .navigationSubtitle("\(model.workspace.auditedRepositories.count) repositories chosen")
    }
}
