import SwiftUI

struct FixProgressHeader: View {
    @Environment(AppModel.self) private var model
    let run: FixRun

    var body: some View {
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
    }
}
