import OditCore
import SwiftUI

struct FixSummary: View {
    let finding: Finding
    let fix: LocalFix

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.related) {
            Text("What Changed")
                .font(.headline)
            MarkdownText(markdown: fix.summary)
            Text(verbatim: "\(finding.id) · \(fix.model ?? fix.agentID)")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
