import OditCore
import SwiftUI

struct ReviewsScene: Scene {
    let model: AppModel

    var body: some Scene {
        WindowGroup("Review Comments", id: WindowID.reviews, for: Finding.ID.self) { $findingID in
            ReviewsWindow(findingID: findingID)
                .environment(model)
        }
        .defaultSize(width: Layout.fixWindowWidth, height: Layout.fixWindowHeight)
        .defaultLaunchBehavior(.suppressed)
        .restorationBehavior(.disabled)
        .commandsRemoved()
    }
}
