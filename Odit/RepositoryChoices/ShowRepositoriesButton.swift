import OditCore
import SwiftUI

struct ShowRepositoriesButton: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openWindow) private var openWindow
    @AppStorage(DefaultsKey.hasCompletedOnboarding) private var hasCompletedOnboarding = false

    var body: some View {
        Button("All Repositories", action: show)
            .keyboardShortcut(Shortcuts.allRepositories)
            .disabled(!hasCompletedOnboarding)
    }

    private func show() {
        model.sidebarSelection = .allRepositories
        openWindow(id: WindowID.main)
    }
}
