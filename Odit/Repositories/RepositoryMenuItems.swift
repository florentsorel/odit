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
            AuditNowButton(target: target)
                .keyboardShortcut(Shortcuts.auditNow)
            AuditWithModelMenu(target: target)
            QueueButton(target: target)
                .keyboardShortcut(Shortcuts.auditNext)
            Divider()
            Button("Remove from Audits", action: stopAuditing)
        }
        .disabled(repository == nil)
    }

    private func stopAuditing() {
        model[isIncluded: target] = false
    }
}
