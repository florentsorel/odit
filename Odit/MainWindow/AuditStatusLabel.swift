import OditCore
import SwiftUI

struct AuditStatusLabel: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: Spacing.tight) {
                Text(model.statusTitle)
                if let note = model.statusNote {
                    Text(note)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        } icon: {
            Image(systemName: model.status.symbolName)
                .foregroundStyle(model.status.needsAttention ? AnyShapeStyle(.orange) : AnyShapeStyle(.primary))
        }
    }
}
