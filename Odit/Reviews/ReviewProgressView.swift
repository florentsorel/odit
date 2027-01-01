import OditCore
import SwiftUI

/// The window has nothing else to show while the agent works, so the log takes all of it.
struct ReviewProgressView: View {
    let run: FixRun

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.related) {
            FixProgressHeader(run: run)
            CurrentActivityLabel(progress: run.progress)
            AuditLog(entries: run.progress.entries, height: nil)
        }
        .padding([.horizontal, .top], Spacing.section)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
