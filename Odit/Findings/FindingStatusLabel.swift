import OditCore
import SwiftUI

struct FindingStatusLabel: View {
    let status: FindingStatus

    var body: some View {
        HStack(spacing: Spacing.tight) {
            if status == .fixingLocally {
                ProgressView()
                    .controlSize(.small)
                    .accessibilityHidden(true)
            }
            Text(status.title)
                .foregroundStyle(.secondary)
        }
    }
}
