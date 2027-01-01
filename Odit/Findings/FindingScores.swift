import OditCore
import SwiftUI

struct FindingScores: View {
    let finding: Finding

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            VStack(alignment: .leading, spacing: Spacing.tight) {
                Text("Score \(finding.score)")
                    .font(.headline)
                Text("Impact × reach × confidence ÷ effort. The highest scores are worth fixing first.")
                    .foregroundStyle(.secondary)
            }
            Grid(alignment: .leading, horizontalSpacing: Spacing.group, verticalSpacing: Spacing.group) {
                GridRow {
                    FindingScoreCell(title: "Impact", value: finding.impact)
                    FindingScoreCell(title: "Reach", value: finding.exposure)
                }
                GridRow {
                    FindingScoreCell(title: "Confidence", value: finding.confidence)
                    FindingScoreCell(title: "Effort", value: finding.effort)
                }
            }
        }
    }
}
