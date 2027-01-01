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
            Toggle("Pick More Often", isOn: $model[isPriority: target])
                .disabled(repository?.mode == .manual)
            Divider()
            Button(action: toggleQueue) {
                Text(model.isQueued(target) ? "Remove from Queue" : "Add to Queue")
            }
            .keyboardShortcut(Shortcuts.auditNext)
            Divider()
            Button("Stop Auditing", action: stopAuditing)
        }
        .disabled(repository == nil)
    }

    private func toggleQueue() {
        model.toggleQueue(for: target)
    }

    private func stopAuditing() {
        model[isIncluded: target] = false
    }
}
