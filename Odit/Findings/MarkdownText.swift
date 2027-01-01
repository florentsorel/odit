import OditCore
import SwiftUI

struct MarkdownText: View {
    let markdown: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.related) {
            ForEach(MarkdownBlock.blocks(in: markdown)) { block in
                MarkdownBlockView(block: block)
            }
        }
        .textSelection(.enabled)
    }
}
