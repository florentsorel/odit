import SwiftUI

struct MainScene: Scene {
    let model: AppModel
    let isPresentedAtLaunch: Bool

    var body: some Scene {
        Window("Odit", id: WindowID.main) {
            MainWindow()
                .environment(model)
                .frame(minWidth: Layout.mainWindowMinWidth, minHeight: Layout.mainWindowMinHeight)
        }
        .defaultSize(width: Layout.mainWindowDefaultWidth, height: Layout.mainWindowDefaultHeight)
        .defaultPosition(.center)
        .defaultLaunchBehavior(isPresentedAtLaunch ? .presented : .suppressed)
        .commands {
            SidebarCommands()
            InspectorCommands()
            AuditCommands(model: model)
            RepositoryCommands(model: model)
            FindingCommands(model: model)
        }
    }
}
