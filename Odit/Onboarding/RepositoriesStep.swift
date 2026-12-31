import OditCore
import SwiftUI

struct RepositoriesStep: View {
    @Environment(AppModel.self) private var model
    @State private var searchText = ""

    var body: some View {
        VStack(alignment: .leading) {
            OnboardingStepHeader(
                title: "Choose repositories",
                subtitle: "Automatic: Odit audits the repository when its turn comes. Manual: only when you ask."
            )
            HStack {
                TextField("Filter", text: $searchText, prompt: Text("Filter repositories"))
                    .textFieldStyle(.roundedBorder)
                Button("Select All", action: selectAll)
                Button("Deselect All", action: deselectAll)
            }
            RepositoryChoiceList(searchText: searchText)
                .frame(height: Layout.onboardingListHeight)
            Text("\(model.workspace.auditedRepositories.count) repositories chosen")
                .foregroundStyle(.secondary)
        }
    }

    private func selectAll() {
        setIncluded(true)
    }

    private func deselectAll() {
        setIncluded(false)
    }

    private func setIncluded(_ isIncluded: Bool) {
        model.workspace.setIncluded(isIncluded, for: model.workspace.selectableRepositoryIDs(matching: searchText))
    }
}
