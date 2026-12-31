import OditCore
import SwiftUI

struct RepositoryMenuItems: View {
    @Environment(AppModel.self) private var model
    let target: RepositoryTarget

    var body: some View {
        @Bindable var model = model
        let repository = model.repository(for: target)
        Group {
            AuditModePicker(mode: $model[modeOf: target])
                .pickerStyle(.inline)
            Toggle("Audit before the other repositories", isOn: $model[isPriority: target])
                .disabled(repository?.mode == .manual)
            Divider()
            Button(action: toggleQueue) {
                Text(model.isQueued(target) ? "Cancel the Queued Audit" : "Audit Next")
            }
            .keyboardShortcut(Shortcuts.auditNext)
        }
        .disabled(repository == nil)
    }

    private func toggleQueue() {
        model.toggleQueue(for: target)
    }
}
