import SwiftUI

struct FindingScoreCell: View {
    let title: LocalizedStringResource
    let value: Int

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.tight) {
            Text(title)
                .foregroundStyle(.secondary)
            Text("\(value) out of 5")
                .font(.headline)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
