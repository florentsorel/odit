import OditCore
import SwiftUI

struct OrganizationsStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Spacing.group) {
            OnboardingStepHeader(
                title: "Choose organizations",
                subtitle: "These are the organizations your GitHub account can read. One with no repository may still have to approve Odit."
            )
            List($model.workspace.organizations) { $organization in
                OrganizationChoiceRow(
                    organization: $organization,
                    repositoryCount: model.workspace.repositoryCount(in: organization.id)
                )
            }
            .listStyle(.bordered)
            if let error = model.gitHubError {
                GitHubErrorLabel(error: error)
            }
            RepositoryReloadControl()
        }
    }
}
