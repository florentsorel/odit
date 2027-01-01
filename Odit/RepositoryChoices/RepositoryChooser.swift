import OditCore
import SwiftUI

struct RepositoryChooser: View {
    @Environment(AppModel.self) private var model
    @AppStorage(DefaultsKey.organizationColumnWidth) private var columnWidth = Layout.organizationColumnIdealWidth
    @State private var organizationID: Organization.ID?

    var body: some View {
        HStack(spacing: 0) {
            OrganizationColumn(selection: $organizationID)
                .frame(width: columnWidth)
            ColumnResizer(title: "Organizations", width: $columnWidth, widths: Layout.organizationColumnWidths)
            RepositoryColumn(organizationID: organizationID)
        }
        .onChange(of: model.workspace.organizations, initial: true, keepOrganizationReachable)
    }

    private func keepOrganizationReachable() {
        organizationID = model.workspace.organizationToShow(insteadOf: organizationID)
    }
}
