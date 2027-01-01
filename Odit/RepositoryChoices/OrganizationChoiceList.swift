import OditCore
import SwiftUI

struct OrganizationChoiceList: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        List($model.workspace.organizations) { $organization in
            OrganizationChoiceRow(
                organization: $organization,
                repositoryCount: model.workspace.repositoryCount(in: organization.id)
            )
        }
        .choiceListStyle()
    }
}
