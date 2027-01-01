import OditCore
import SwiftUI

/// The smallest width of the window comes from its columns. With one around them, macOS opens the inspector as if the
/// window grew, which pushes the sidebar out of it during the animation.
struct MainWindow: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        NavigationSplitView {
            Sidebar(selection: $model.sidebarSelection)
        } detail: {
            DetailColumn()
                .navigationSplitViewColumnWidth(min: contentMinWidth, ideal: Layout.contentIdealWidth)
        }
        .findingInspector()
        .sheet(item: $model.findingPendingRejection, content: RejectSheet.init)
        .sheet(item: $model.findingPendingPullRequest, content: PullRequestSheet.init)
        .deleteFindingAlert()
        .discardFixAlert(for: $model.findingPendingDiscard)
    }

    private var contentMinWidth: Double {
        model.sidebarSelection == .allRepositories ? Layout.repositoryChooserMinWidth : Layout.contentMinWidth
    }
}

#Preview {
    MainWindow()
        .environment(AppModel.sample())
}
