import SwiftUI

struct FinishedAuditLabel: View {
    let audit: FinishedAudit

    var body: some View {
        HStack(spacing: Spacing.related) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .frame(width: Layout.stepIconWidth)
            Text("Audit finished")
            Text("\(audit.findingCount) new findings")
                .foregroundStyle(.secondary)
            Spacer()
            Text(audit.duration, format: .time(pattern: .minuteSecond))
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}
