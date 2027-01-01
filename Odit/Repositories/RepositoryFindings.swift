import OditCore
import SwiftUI

struct RepositoryFindings: View {
    @Environment(AppModel.self) private var model
    let repositoryID: Repository.ID
    @State private var searchText = ""

    var body: some View {
        @Bindable var model = model
        FindingsList(
            findings: model.workspace.findings(in: repositoryID, search: searchText),
            showsRepository: false,
            isSearching: !searchText.isEmpty,
            selection: $model.selectedFindingID
        )
        .searchable(text: $searchText, prompt: Text("Search findings"))
    }
}
