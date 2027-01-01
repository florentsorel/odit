import SwiftUI

struct RepositoryReloadControl: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(spacing: Spacing.related) {
            Button("Reload from GitHub", action: model.reloadRepositories)
                .disabled(model.isLoadingRepositories)
            if model.isLoadingRepositories {
                ProgressView()
                    .controlSize(.small)
                Text("Loading your repositories…")
                    .foregroundStyle(.secondary)
            }
        }
    }
}
