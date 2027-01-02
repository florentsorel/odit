import AppKit
import SwiftUI

struct MainScene: Scene {
    @Environment(\.openWindow) private var openWindow
    @Environment(\.openSettings) private var openSettings
    let model: AppModel
    let isPresentedAtLaunch: Bool

    var body: some Scene {
        Window("Odit", id: WindowID.main) {
            MainWindow()
                .followsFront(as: .main)
                .environment(model)
                .frame(minHeight: Layout.mainWindowMinHeight)
        }
        .defaultSize(width: Layout.mainWindowDefaultWidth, height: Layout.mainWindowDefaultHeight)
        .defaultPosition(.center)
        .defaultLaunchBehavior(isPresentedAtLaunch ? .presented : .suppressed)
        .commands {
            SidebarCommands()
            AuditCommands(model: model)
            RepositoryCommands(model: model)
            FindingCommands(model: model)
        }
        .onChange(of: model.windowRequest, initial: true, openRequestedWindow)
    }

    /// A scene is there even when every window is closed, unlike a view.
    private func openRequestedWindow() {
        guard let request = model.windowRequest else { return }
        model.windowRequest = nil
        switch request {
        case .main: openWindow(id: WindowID.main)
        case .fix(let id): openWindow(id: WindowID.fix, value: id)
        case .reviews(let id): openWindow(id: WindowID.reviews, value: id)
        case .gitHubSettings:
            model.settingsTab = .gitHub
            openSettings()
        }
        NSApp.activate()
    }
}
