import OditCore
import SwiftUI

struct RepositoriesStep: View {
    @Environment(AppModel.self) private var model
    @State private var searchText = ""

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            OnboardingStepHeader(
                title: "Choose repositories",
                subtitle: "Automatic: Odit picks the repository by itself, at random. Manual: only when you ask."
            )
            HStack(spacing: Spacing.related) {
                SearchField(text: $searchText, prompt: "Filter repositories", controlSize: .large)
                Button("Select All", action: selectAll)
                Button("Deselect All", action: deselectAll)
            }
            .controlSize(.large)
            RepositoryChoiceList(searchText: searchText)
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
