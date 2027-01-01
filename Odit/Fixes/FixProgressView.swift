import OditCore
import SwiftUI

struct FixProgressView: View {
    @Environment(AppModel.self) private var model
    @AppStorage(DefaultsKey.showsAuditDetails) private var showsDetails = false
    let run: FixRun

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.related) {
            HStack(spacing: Spacing.related) {
                ProgressView()
                    .controlSize(.small)
                    .accessibilityHidden(true)
                Text("Writing the fix…")
                    .font(.headline)
                Spacer()
                Text(run.start, style: .timer)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                Button("Stop", action: model.stopFix)
                    .accessibilityLabel("Stop Fix")
            }
            DisclosureGroup(isExpanded: $showsDetails) {
                AuditLog(entries: run.progress.entries, height: Layout.fixLogHeight)
            } label: {
                CurrentActivityLabel(progress: run.progress)
            }
        }
    }
}
