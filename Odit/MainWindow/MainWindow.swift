import OditCore
import SwiftUI

struct MainWindow: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        NavigationSplitView {
            Sidebar(selection: $model.sidebarSelection)
        } detail: {
            DetailColumn()
        }
        .findingInspector()
        .sheet(item: $model.findingPendingRejection, content: RejectSheet.init)
        .sheet(item: $model.findingPendingPullRequest, content: PullRequestSheet.init)
        .deleteFindingAlert()
        .discardFixAlert(for: $model.findingPendingDiscard)
    }
}

#Preview {
    MainWindow()
        .environment(AppModel.sample())
}
