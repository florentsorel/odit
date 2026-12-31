import OditCore
import SwiftUI

struct FindingsPage: View {
    @Environment(AppModel.self) private var model
    let filter: FindingFilter
    @State private var searchText = ""

    var body: some View {
        @Bindable var model = model
        FindingsList(
            findings: model.workspace.findings(matching: filter, search: searchText),
            showsRepository: true,
            isSearching: !searchText.isEmpty,
            selection: $model.selectedFindingID
        )
        .searchable(text: $searchText, prompt: Text("Search findings"))
        .findingInspector(for: model.selectedFindingID)
        .navigationTitle(Text(filter.title))
    }
}
