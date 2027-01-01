import OditCore
import SwiftUI

struct RepositoryChooser: View {
    @Environment(AppModel.self) private var model
    @State private var organizationID: Organization.ID?

    var body: some View {
        HStack(spacing: 0) {
            OrganizationColumn(selection: $organizationID)
                .frame(width: Layout.organizationColumnWidth)
            Divider()
            RepositoryColumn(organizationID: organizationID)
        }
        .onChange(of: model.workspace.organizations, initial: true, keepOrganizationReachable)
    }

    private func keepOrganizationReachable() {
        organizationID = model.workspace.organizationToShow(insteadOf: organizationID)
    }
}
