import OditCore
import SwiftUI

struct SearchableFindings: View {
    @Environment(AppModel.self) private var model
    let showsRepository: Bool
    let findings: (_ search: String) -> [Finding]
    @State private var searchText = ""

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            SearchField(text: $searchText, prompt: "Search findings")
                .padding(.horizontal, Spacing.group)
                .padding(.vertical, Spacing.related)
            Divider()
            FindingsList(
                findings: findings(searchText),
                showsRepository: showsRepository,
                isSearching: !searchText.isEmpty,
                selection: $model.selectedFindingID
            )
        }
    }
}
