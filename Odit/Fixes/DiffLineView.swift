import OditCore
import SwiftUI

struct DiffLineView: View {
    let line: FileDiff.Line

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
        .background(line.kind.color.opacity(0.18))
    }

    private func number(_ value: Int?) -> some View {
        Text(verbatim: value.map(String.init) ?? " ")
            .foregroundStyle(.secondary)
            .frame(width: Layout.lineNumberWidth, alignment: .trailing)
            .accessibilityHidden(true)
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
