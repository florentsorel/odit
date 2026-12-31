import OditCore
import SwiftUI

struct OrganizationChoiceRow: View {
    @Binding var organization: Organization
    let repositoryCount: Int

    var body: some View {
        HStack {
            Toggle(isOn: $organization.isSelected) {
                Text(verbatim: organization.id)
            }
            .toggleStyle(.checkbox)
            Spacer()
            Text("\(repositoryCount) repositories")
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, Layout.rowVerticalPadding)
    }
}
