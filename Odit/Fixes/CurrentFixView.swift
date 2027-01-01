import OditCore
import SwiftUI

struct CurrentFixView: View {
    @Environment(AppModel.self) private var model
    let run: FixRun

    var body: some View {
        Label("Fixing \(run.finding.id)…", systemImage: "hammer")
        HStack(spacing: Spacing.related) {
            ProgressView()
                .controlSize(.small)
                .accessibilityHidden(true)
            Text(run.start, style: .timer)
                .monospacedDigit()
                .foregroundStyle(.secondary)
            Spacer()
            Button("Show Finding", action: model.showCurrentFix)
        }
    }
}
