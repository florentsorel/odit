import OditCore
import SwiftUI

struct AuditStatusBar: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.related) {
            Label {
                Text(model.statusTitle)
            } icon: {
                Image(systemName: model.status.symbolName)
                    .foregroundStyle(model.status == .disconnected ? AnyShapeStyle(.orange) : AnyShapeStyle(.primary))
            }
            if model.status == .disconnected {
                OpenSettingsButton(title: "Reconnect…", tab: .gitHub)
            }
            if let run = model.currentAudit {
                CurrentAuditView(run: run)
            }
            if let run = model.currentFix {
                CurrentFixView(run: run)
            }
            if let error = model.runError {
                AuditErrorView(error: error)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.group)
    }
}
