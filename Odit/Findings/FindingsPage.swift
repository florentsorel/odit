import OditCore
import SwiftUI

struct FindingsPage: View {
    @Environment(AppModel.self) private var model
    let filter: FindingFilter

    var body: some View {
        SearchableFindings(showsRepository: true, scopes: scopes) { search, scope in
            model.workspace.findings(matching: filter, search: search).filter { scope.contains($0.status) }
        }
        .navigationTitle(Text(filter.title))
    }

    private var scopes: [FindingScope] {
        filter == .closed ? [.closed, .fixed, .rejected] : [.open]
    }
}
