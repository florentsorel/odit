import OditCore
import SwiftUI

struct ReviewExcerpt: View {
    let hunk: FileDiff.Hunk

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(hunk.lines.enumerated()), id: \.offset) { position, line in
                DiffLineView(line: line, blockPosition: hunk.blockPosition(ofLineAt: position))
            }
        }
        .padding(.vertical, Spacing.tight)
        .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: Layout.codeCornerRadius))
    }
}
