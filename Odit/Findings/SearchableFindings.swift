import OditCore
import SwiftUI

struct SearchableFindings: View {
    @Environment(AppModel.self) private var model
    let showsRepository: Bool
    let scopes: [FindingScope]
    let findings: (_ search: String, _ scope: FindingScope) -> [Finding]
    @State private var searchText = ""
    @State private var scope: FindingScope

    init(
        showsRepository: Bool,
        scopes: [FindingScope],
        findings: @escaping (_ search: String, _ scope: FindingScope) -> [Finding]
    ) {
        self.showsRepository = showsRepository
        self.scopes = scopes
        self.findings = findings
        _scope = State(initialValue: scopes[0])
    }

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            HStack(spacing: Spacing.related) {
                SearchField(text: $searchText, prompt: "Search findings")
                if scopes.count > 1 {
                    FindingScopePicker(scopes: scopes, selection: $scope)
                }
            }
            .padding(.horizontal, Spacing.group)
            .padding(.vertical, Spacing.related)
            Divider()
            FindingsList(
                groups: FindingGroup.groups(of: findings(searchText, scope)),
                showsRepository: showsRepository,
                emptyReason: searchText.isEmpty ? .scope(scope) : .search,
                selection: $model.selectedFindingIDs
            )
        }
        .onChange(of: scope, clearSelection)
    }

    private func clearSelection() {
        model.selectedFindingIDs = []
    }
}
