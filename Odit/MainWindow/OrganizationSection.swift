import OditCore
import SwiftUI

struct OrganizationSection: View {
    @Environment(AppModel.self) private var model
    let organization: Organization

    var body: some View {
        Section(organization.id) {
            ForEach(model.workspace.auditedRepositories(in: organization.id)) { repository in
                RepositorySidebarRow(repository: repository)
                    .badge(model.workspace.triageCount(in: repository.id))
                    .tag(SidebarItem.repository(repository.id))
                    .contextMenu {
                        RepositoryMenuItems(target: .repository(repository.id))
                    }
            }
        }
    }
}
