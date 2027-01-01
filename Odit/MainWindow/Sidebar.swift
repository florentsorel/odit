import OditCore
import SwiftUI

struct Sidebar: View {
    @Environment(AppModel.self) private var model
    @Binding var selection: SidebarItem?

    var body: some View {
        List(selection: $selection) {
            Section("Findings") {
                ForEach(FindingFilter.allCases) { filter in
                    FindingFilterRow(filter: filter)
                        .tag(SidebarItem.findings(filter))
                }
            }
            Section("Audits") {
                QueueSidebarRow()
                    .tag(SidebarItem.queue)
                Label("All Repositories", systemImage: "folder")
                    .tag(SidebarItem.allRepositories)
            }
            ForEach(model.workspace.auditedOrganizations) { organization in
                OrganizationSection(organization: organization)
            }
        }
        .navigationSplitViewColumnWidth(
            min: Layout.sidebarMinWidth,
            ideal: Layout.sidebarIdealWidth,
            max: Layout.sidebarMaxWidth
        )
        .safeAreaInset(edge: .bottom) {
            AuditStatusBar()
        }
    }
}
