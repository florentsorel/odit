import SwiftUI

struct RepositoriesSettingsPane: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            Text("Organizations")
                .font(.headline)
            OrganizationChoiceList()
                .frame(height: Layout.settingsOrganizationsHeight)
            OrganizationAccessControl()
            Text("Repositories")
                .font(.headline)
                .padding(.top, Spacing.related)
            RepositoryChooser()
                .frame(height: Layout.settingsRepositoriesHeight)
        }
        .scenePadding()
    }
}
