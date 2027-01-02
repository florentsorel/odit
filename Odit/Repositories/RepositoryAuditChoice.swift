import OditCore
import SwiftUI

struct RepositoryAuditChoice: View {
    @Environment(AppModel.self) private var model
    let repository: Repository

    var body: some View {
        @Bindable var model = model
        Section {
            AuditModePicker(mode: $model[modeOf: target])
                .pickerStyle(.segmented)
            if repository.mode == .automatic {
                Toggle(isOn: $model[isPriority: target]) {
                    Text("Pick more often")
                    Text("Three times more likely to be picked than the others.")
                }
            }
            if let date = model.workspace.skippedUntil(repository.id, at: model.auditStatusDate) {
                Label {
                    Text("Skipped until \(date.relativeText), because its last audits failed. You can still audit it now.")
                } icon: {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                }
            }
        } footer: {
            Text(repository.mode.explanation)
        }
    }

    private var target: RepositoryTarget {
        .repository(repository.id)
    }
}
