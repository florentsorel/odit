import OditCore
import SwiftUI

struct FileDiffHeader: View {
    let file: FileDiff

    var body: some View {
        HStack(spacing: Spacing.related) {
            Text(verbatim: file.path)
                .font(.headline)
                .lineLimit(1)
                .truncationMode(.middle)
            if let detail = file.change.detail {
                Text(detail)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(verbatim: "+\(file.addedLineCount)")
                .foregroundStyle(.green)
                .accessibilityLabel(Text("\(file.addedLineCount) lines added"))
            Text(verbatim: "−\(file.removedLineCount)")
                .foregroundStyle(.red)
                .accessibilityLabel(Text("\(file.removedLineCount) lines removed"))
        }
        .monospacedDigit()
    }
}

extension FileDiff.Change {
    fileprivate var detail: LocalizedStringResource? {
        switch self {
        case .added: "New file"
        case .deleted: "Deleted"
        case .modified: nil
        case .renamed(let origin): "Renamed from \(origin)"
        }
    }
}
