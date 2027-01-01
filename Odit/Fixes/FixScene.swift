import OditCore
import SwiftUI

struct FixScene: Scene {
    let model: AppModel

    var body: some Scene {
        WindowGroup("Fix", id: WindowID.fix, for: Finding.ID.self) { $findingID in
            FixWindow(findingID: findingID)
                .environment(model)
        }
        .defaultSize(width: Layout.fixWindowWidth, height: Layout.fixWindowHeight)
        .defaultLaunchBehavior(.suppressed)
        .restorationBehavior(.disabled)
        .commandsRemoved()
    }
}
