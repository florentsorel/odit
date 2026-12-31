import OditCore
import SwiftUI

struct OrganizationsStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading) {
            OnboardingStepHeader(
                title: "Choose organizations",
                subtitle: "These are the organizations your GitHub account can read. You can change this later."
            )
            List($model.workspace.organizations) { $organization in
                OrganizationChoiceRow(
                    organization: $organization,
                    repositoryCount: model.workspace.repositoryCount(in: organization.id)
                )
            }
            .listStyle(.bordered)
            .frame(height: Layout.onboardingListHeight)
        }
    }
}
