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
            }
            ForEach(model.workspace.selectedOrganizations) { organization in
                OrganizationSection(organization: organization)
            }
        }
        .navigationSplitViewColumnWidth(min: Layout.sidebarMinWidth, ideal: Layout.sidebarIdealWidth)
        .safeAreaInset(edge: .bottom) {
            VStack(alignment: .leading, spacing: 0) {
                OpenSettingsButton(title: "Choose Repositories…", tab: .repositories)
                    .padding(.horizontal, Spacing.group)
                AuditStatusBar()
            }
        }
    }
}
