import OditCore
import SwiftUI

struct FileDiffView: View {
    let file: FileDiff
    @State private var isExpanded = true

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            content
                .padding(.vertical, Spacing.tight)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.quaternary.opacity(0.4), in: .rect(cornerRadius: Layout.codeCornerRadius))
        } label: {
            FileDiffHeader(file: file)
        }
    }

    @ViewBuilder private var content: some View {
        if file.isBinary {
            Text("This file is not text.")
                .foregroundStyle(.secondary)
                .padding(Spacing.related)
        } else {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(file.hunks.enumerated()), id: \.offset) { index, hunk in
                    if index > 0 || !hunk.context.isEmpty {
                        HunkHeader(context: hunk.context)
                    }
                    ForEach(Array(hunk.lines.enumerated()), id: \.offset) { position, line in
                        DiffLineView(line: line, blockPosition: hunk.blockPosition(ofLineAt: position))
                    }
                }
            }
            .textSelection(.enabled)
        }
    }
}
