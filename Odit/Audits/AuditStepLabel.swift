import OditCore
import SwiftUI

struct AuditStepLabel: View {
    let step: AuditProgress.Step
    let progress: AuditProgress

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.related) {
            icon
                .frame(width: Layout.stepIconWidth)
            VStack(alignment: .leading, spacing: 0) {
                Text(step.title)
                    .foregroundStyle(step > progress.step ? .secondary : .primary)
                if step == .reading, progress.readFileCount > 0 {
                    Text("\(progress.readFileCount) files read")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(Text(state))
    }

    @ViewBuilder private var icon: some View {
        if step < progress.step {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
        } else if step == progress.step {
            ProgressView()
                .controlSize(.small)
        } else {
            Image(systemName: "circle")
                .foregroundStyle(.secondary)
        }
    }

    private var state: LocalizedStringResource {
        if step < progress.step {
            "Done"
        } else if step == progress.step {
            "In Progress"
        } else {
            "Not started"
        }
    }
}
