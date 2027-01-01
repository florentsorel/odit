import SwiftUI

struct AuditCommands: Commands {
    @Bindable var model: AppModel

    var body: some Commands {
        CommandMenu("Audit") {
            Group {
                AuditNextButton()
                StopAuditButton()
                    .keyboardShortcut(Shortcuts.stopAudit)
            }
            .environment(model)
            Divider()
            Toggle("Pause Audits", isOn: $model.isPaused)
        }
    }
}
