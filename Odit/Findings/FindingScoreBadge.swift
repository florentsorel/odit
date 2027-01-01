import SwiftUI

struct FindingScoreBadge: View {
    let score: Int

    var body: some View {
        VStack(spacing: 0) {
            Text(score, format: .number)
                .font(.title3)
                .monospacedDigit()
            Text("Score")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(width: Layout.scoreColumnWidth)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Score \(score)"))
    }
}
