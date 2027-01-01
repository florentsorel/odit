import SwiftUI

struct NoRepositoryView: View {
    @Environment(AppModel.self) private var model
    let searchText: String

    var body: some View {
        if !searchText.isEmpty {
            ContentUnavailableView.search(text: searchText)
        } else if model.isLoadingRepositories {
            ProgressView("Loading your repositories…")
        } else {
            ContentUnavailableView("No Repositories", systemImage: "folder")
        }
    }
}
