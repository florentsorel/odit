import OditCore
import SwiftUI

struct AuditStatusBar: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.tight) {
            Label {
                Text(model.status.title)
            } icon: {
                Image(systemName: model.status.symbolName)
                    .foregroundStyle(model.status == .disconnected ? AnyShapeStyle(.orange) : AnyShapeStyle(.primary))
            }
            if model.status == .disconnected {
                SettingsLink {
                    Text("Reconnect…")
                }
            }
            Text("Sample findings")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.group)
    }
}
