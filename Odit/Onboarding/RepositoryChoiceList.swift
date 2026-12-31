import OditCore
import SwiftUI

struct RepositoryChoiceList: View {
    @Environment(AppModel.self) private var model
    let searchText: String

    var body: some View {
        @Bindable var model = model
        List {
            ForEach(model.workspace.selectedOrganizations) { organization in
                Section(organization.id) {
                    ForEach($model.workspace.repositories) { $repository in
                        if repository.organizationID == organization.id && repository.matches(search: searchText) {
                            RepositoryChoiceRow(repository: $repository)
                        }
                    }
                }
            }
        }
        .listStyle(.bordered)
    }
}
