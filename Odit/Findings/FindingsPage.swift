import OditCore
import SwiftUI

struct FindingsPage: View {
    @Environment(AppModel.self) private var model
    let filter: FindingFilter

    var body: some View {
        SearchableFindings(showsRepository: true) { search in
            model.workspace.findings(matching: filter, search: search)
        }
        .navigationTitle(Text(filter.title))
    }
}
