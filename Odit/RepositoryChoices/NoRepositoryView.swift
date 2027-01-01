import OditCore
import SwiftUI

struct NoRepositoryView: View {
    @Environment(AppModel.self) private var model
    let searchText: String
    let visibility: VisibilityFilter

    var body: some View {
        if !searchText.isEmpty {
            ContentUnavailableView.search(text: searchText)
        } else if model.isLoadingRepositories {
            ProgressView("Loading your repositories…")
        } else {
            ContentUnavailableView {
                Label {
                    Text(visibility.emptyTitle)
                } icon: {
                    Image(systemName: "folder")
                }
            }
        }
    }
}
