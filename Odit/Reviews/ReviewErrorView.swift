import OditCore
import SwiftUI

struct ReviewErrorView: View {
    let error: AuditError

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: Spacing.related) {
                Text(error.message)
                    .font(.headline)
                if let details = error.details {
                    MarkdownText(markdown: details)
                }
            }
        } icon: {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
        }
    }
}
