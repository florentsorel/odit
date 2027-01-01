import OditCore
import SwiftUI

struct SelectAllButton: View {
    @Environment(AppModel.self) private var model
    let repositories: [Repository]

    var body: some View {
        Button(action: toggleAll) {
            Text(areAllIncluded ? "Deselect All" : "Select All")
        }
        .fixedSize()
        .disabled(repositories.isEmpty)
    }

    private var areAllIncluded: Bool {
        !repositories.isEmpty && repositories.allSatisfy(\.isIncluded)
    }

    private func toggleAll() {
        model.workspace.setIncluded(!areAllIncluded, for: Set(repositories.map(\.id)))
    }
}
