import OditCore
import SwiftUI

struct DiffLineView: View {
    let line: FileDiff.Line
    let blockPosition: FileDiff.BlockPosition?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.related) {
            number(line.oldNumber)
            number(line.newNumber)
            Text(verbatim: line.kind.marker)
            Text(verbatim: line.text.isEmpty ? " " : line.text)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.callout)
        .monospaced()
        .padding(.horizontal, Spacing.related)
        .background(line.kind.color.opacity(0.18), in: blockShape)
    }

    private var blockShape: UnevenRoundedRectangle {
        let top = blockPosition.startsBlock ? Layout.codeCornerRadius : 0
        let bottom = blockPosition.endsBlock ? Layout.codeCornerRadius : 0
        return UnevenRoundedRectangle(
            topLeadingRadius: top,
            bottomLeadingRadius: bottom,
            bottomTrailingRadius: bottom,
            topTrailingRadius: top
        )
    }

    private func number(_ value: Int?) -> some View {
        Text(verbatim: value.map(String.init) ?? " ")
            .foregroundStyle(.secondary)
            .frame(width: Layout.lineNumberWidth, alignment: .trailing)
            .accessibilityHidden(true)
    }
}

extension FileDiff.BlockPosition? {
    fileprivate var startsBlock: Bool {
        self == .first || self == .only
    }

    fileprivate var endsBlock: Bool {
        self == .last || self == .only
    }
}

extension FileDiff.Line.Kind {
    fileprivate var marker: String {
        switch self {
        case .context: " "
        case .added: "+"
        case .removed: "−"
        }
    }

    fileprivate var color: Color {
        switch self {
        case .context: .clear
        case .added: .green
        case .removed: .red
        }
    }
}
