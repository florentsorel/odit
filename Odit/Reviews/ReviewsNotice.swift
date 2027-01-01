import OditCore
import SwiftUI

struct ReviewsNotice: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openWindow) private var openWindow
    let finding: Finding

    var body: some View {
        if finding.localFix?.reviewFix != nil {
            notice(Text("The changes for the review are ready to be pushed."))
        } else if let run = model.currentFix, run.finding.id == finding.id {
            notice(Text("The agent is answering the review…"))
        } else if !threads.isEmpty {
            notice(Text("\(threads.count) review comments to answer"))
        }
    }

    private func notice(_ text: Text) -> some View {
        VStack(alignment: .leading, spacing: Spacing.related) {
            Label {
                text
            } icon: {
                Image(systemName: "text.bubble")
            }
            Button("Answer Review", action: open)
        }
    }

    private var threads: [ReviewThread] {
        model.unansweredThreads(of: finding)
    }

    private func open() {
        openWindow(id: WindowID.reviews, value: finding.id)
    }
}
