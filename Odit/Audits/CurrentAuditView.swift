import SwiftUI

struct CurrentAuditView: View {
    @Environment(AppModel.self) private var model
    let run: AuditRun

    var body: some View {
        HStack(spacing: Spacing.related) {
            ProgressView()
                .controlSize(.small)
                .accessibilityHidden(true)
            Text(run.start, style: .timer)
                .monospacedDigit()
                .foregroundStyle(.secondary)
            Spacer()
            Button("Show Progress", action: model.showCurrentAudit)
        }
    }
}
