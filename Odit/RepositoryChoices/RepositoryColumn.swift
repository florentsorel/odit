import OditCore
import SwiftUI

struct RepositoryColumn: View {
    @Environment(AppModel.self) private var model
    let organizationID: Organization.ID?
    @State private var searchText = ""

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Spacing.related) {
                SearchField(text: $searchText, prompt: "Filter repositories")
                SelectAllButton(repositories: repositories)
            }
            .choiceColumnHeader()
            Divider()
            List(repositories) { repository in
                RepositoryChoiceRow(repository: repository)
            }
            .scrollContentBackground(.hidden)
            .id(organizationID)
            .overlay {
                if repositories.isEmpty {
                    NoRepositoryView(searchText: searchText)
                }
            }
        }
    }

    private var repositories: [Repository] {
        organizationID.map { model.workspace.repositories(in: $0, search: searchText) } ?? []
    }
}
