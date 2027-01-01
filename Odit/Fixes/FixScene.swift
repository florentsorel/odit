import OditCore
import SwiftUI

struct FixScene: Scene {
    let model: AppModel

    var body: some Scene {
        WindowGroup("Fix", id: WindowID.fix, for: Finding.ID.self) { $findingID in
            if let finding = findingID.flatMap({ model.workspace.finding(id: $0) }), let fix = finding.localFix {
                FixReview(finding: finding, fix: fix)
                    .environment(model)
            } else {
                ContentUnavailableView("This Fix No Longer Exists", systemImage: "hammer")
            }
        }
        .defaultSize(width: Layout.fixWindowWidth, height: Layout.fixWindowHeight)
        .defaultLaunchBehavior(.suppressed)
        .restorationBehavior(.disabled)
        .commandsRemoved()
    }
}
