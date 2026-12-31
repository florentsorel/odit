import SwiftUI

struct AuditCommands: Commands {
    @Bindable var model: AppModel

    var body: some Commands {
        CommandMenu("Audit") {
            Button("Audit Now", action: model.auditNow)
                .keyboardShortcut(Shortcuts.auditNow)
            Toggle("Pause Audits", isOn: $model.isPaused)
        }
    }
}
