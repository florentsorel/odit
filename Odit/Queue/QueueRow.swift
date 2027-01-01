import OditCore
import SwiftUI

struct QueueRow: View {
    @Environment(AppModel.self) private var model
    let position: Int
    let repository: Repository

    var body: some View {
        HStack(spacing: Spacing.related) {
            Text(position, format: .number)
                .font(.title3)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(width: Layout.scoreColumnWidth, alignment: .trailing)
            VStack(alignment: .leading, spacing: Spacing.tight) {
                Text(verbatim: repository.name)
                Text(verbatim: repository.organizationID)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("Remove from Queue", systemImage: "xmark.circle.fill", action: remove)
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .help("Remove from Queue")
        }
        .padding(.vertical, Layout.rowVerticalPadding)
        .fullWidthSeparator()
    }

    private func remove() {
        model.toggleQueue(for: .repository(repository.id))
    }
}
