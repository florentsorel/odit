import OditCore
import SwiftUI

struct FixWindow: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismissWindow) private var dismissWindow
    let findingID: Finding.ID?

    var body: some View {
        if let findingID, let finding = model.workspace.finding(id: findingID), let fix = finding.localFix {
            FixReview(finding: finding, fix: fix)
        } else {
            ContentUnavailableView("This Fix No Longer Exists", systemImage: "hammer")
                .task(closeWindow)
        }
    }

    /// macOS ignores the request while the confirmation is still on the window, so it is repeated until the window
    /// closes, which ends the task.
    private func closeWindow() async {
        while !Task.isCancelled {
            if let findingID {
                dismissWindow(id: WindowID.fix, value: findingID)
            }
            try? await Task.sleep(for: .milliseconds(100))
        }
    }
}
