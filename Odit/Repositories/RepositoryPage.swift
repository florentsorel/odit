import OditCore
import SwiftUI

struct RepositoryPage: View {
    @Environment(AppModel.self) private var model
    let repository: Repository
    @State private var searchText = ""

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            RepositoryOptions(repository: repository)
            Divider()
            FindingsList(
                findings: model.workspace.findings(in: repository.id, search: searchText),
                showsRepository: false,
                isSearching: !searchText.isEmpty,
                selection: $model.selectedFindingID
            )
        }
        .searchable(text: $searchText, prompt: Text("Search findings"))
        .findingInspector(for: model.selectedFindingID, in: repository.id)
        .navigationTitle(Text(verbatim: repository.name))
        .navigationSubtitle(Text(verbatim: repository.subtitle(queuePosition: model.workspace.queuePosition(of: repository.id))))
    }
}
