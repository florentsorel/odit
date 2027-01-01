import OditCore
import SwiftUI

struct OrganizationColumn: View {
    @Environment(AppModel.self) private var model
    @Binding var selection: Organization.ID?

    var body: some View {
        VStack(spacing: 0) {
            Text("Organizations")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .choiceColumnHeader()
            Divider()
            List(model.workspace.organizations, selection: $selection) { organization in
                OrganizationRow(
                    organization: organization,
                    auditedCount: model.workspace.auditedRepositories(in: organization.id).count,
                    repositoryCount: model.workspace.repositoryCount(in: organization.id)
                )
            }
            .scrollContentBackground(.hidden)
            Divider()
            OrganizationAccessControl()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Spacing.group)
        }
    }
}
