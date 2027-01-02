import OditCore
import SwiftUI

struct FixWindow: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismissWindow) private var dismissWindow
    let findingID: Finding.ID?
    /// Stays on screen while the window closes, once the fix is discarded.
    @State private var lastFinding: Finding?

    var body: some View {
        ZStack {
            if let finding = currentFinding ?? lastFinding, let fix = finding.localFix {
                FixReview(finding: finding, fix: fix)
                    .followsFront(as: .fix(finding.id))
            }
        }
        .onChange(of: currentFinding, initial: true, rememberFinding)
        .task(id: currentFinding == nil, closeWithoutFix)
    }

    private var currentFinding: Finding? {
        guard let findingID, let finding = model.workspace.finding(id: findingID) else { return nil }
        return finding.localFix == nil ? nil : finding
    }

    private func rememberFinding() {
        lastFinding = currentFinding ?? lastFinding
    }

    /// macOS ignores the request while the confirmation is still on the window, so it is repeated until the window
    /// closes, which ends the task.
    private func closeWithoutFix() async {
        while currentFinding == nil, !Task.isCancelled {
            if let findingID {
                dismissWindow(id: WindowID.fix, value: findingID)
            }
            try? await Task.sleep(for: .milliseconds(20))
        }
    }
}
