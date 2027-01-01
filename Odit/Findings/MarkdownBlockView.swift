import OditCore
import SwiftUI

struct MarkdownBlockView: View {
    let block: MarkdownBlock

    var body: some View {
        switch block.kind {
        case .paragraph:
            Text(block.text)
        case .heading:
            Text(block.text)
                .bold()
        case .listItem(let marker, let depth):
            HStack(alignment: .firstTextBaseline, spacing: Spacing.tight) {
                Text(verbatim: marker)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .frame(minWidth: Layout.listMarkerWidth, alignment: .trailing)
                Text(block.text)
            }
            .padding(.leading, Double(depth) * Spacing.group)
        case .code:
            ScrollView(.horizontal) {
                Text(block.text)
                    .font(.callout)
                    .monospaced()
                    .padding(Spacing.related)
            }
            .background(.quaternary, in: .rect(cornerRadius: Layout.codeCornerRadius))
        }
    }
}
