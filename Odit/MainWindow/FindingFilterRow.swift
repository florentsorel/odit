import OditCore
import SwiftUI

struct FindingFilterRow: View {
    @Environment(AppModel.self) private var model
    let filter: FindingFilter

    var body: some View {
        Label {
            Text(filter.title)
        } icon: {
            Image(systemName: filter.symbolName)
        }
        .badge(model.workspace.findings(matching: filter).count)
    }
}
