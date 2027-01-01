import OditCore
import SwiftUI

struct AuditLogRow: View {
    let content: AuditProgress.Entry.Content

    var body: some View {
        if let title = content.title {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.related) {
                Image(systemName: content.symbolName)
                    .frame(width: Layout.stepIconWidth)
                    .accessibilityHidden(true)
                Text(title)
                Text(verbatim: content.details)
                    .monospaced()
                    .lineLimit(2)
                    .truncationMode(.middle)
                    .help(Text(verbatim: content.details))
            }
            .font(.callout)
            .foregroundStyle(.secondary)
        } else {
            MarkdownText(markdown: content.details)
        }
    }
}
