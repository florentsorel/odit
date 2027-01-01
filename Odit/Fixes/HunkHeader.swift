import SwiftUI

struct HunkHeader: View {
    let context: String

    var body: some View {
        Text(verbatim: context.isEmpty ? "⋯" : "⋯ \(context)")
            .font(.callout)
            .monospaced()
            .lineLimit(1)
            .foregroundStyle(.secondary)
            .padding(.horizontal, Spacing.related)
            .padding(.vertical, Spacing.tight)
    }
}
