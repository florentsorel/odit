import OditCore
import SwiftUI

struct RepositoriesStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            OnboardingStepHeader(
                title: "Choose repositories",
                subtitle: "Automatic: Odit picks the repository by itself, at random. Manual: only when you ask. You can change this later in All Repositories."
            )
            RepositoryChooser()
                .background(.quinary, in: RoundedRectangle(cornerRadius: Layout.cardCornerRadius))
                .clipShape(RoundedRectangle(cornerRadius: Layout.cardCornerRadius))
            Text("\(model.workspace.auditedRepositories.count) repositories chosen")
                .foregroundStyle(.secondary)
        }
    }
}
