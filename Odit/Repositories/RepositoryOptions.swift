import OditCore
import SwiftUI

struct RepositoryOptions: View {
    @Environment(AppModel.self) private var model
    let repository: Repository

    var body: some View {
        @Bindable var model = model
        Form {
            AuditModePicker(mode: $model[modeOf: target])
                .pickerStyle(.segmented)
                .fixedSize()
            Text(repository.mode.explanation)
                .foregroundStyle(.secondary)
            Toggle("Audit before the other repositories", isOn: $model[isPriority: target])
                .disabled(repository.mode == .manual)
                .frame(minHeight: Layout.formRowHeight)
            AgentTuningFields(tuning: $model[tuningOf: target], settings: model.tuning)
            LabeledContent("Last audit") {
                LastAuditText(date: repository.lastAudit)
            }
            .frame(minHeight: Layout.formRowHeight)
            LabeledContent("Next audit") {
                RepositoryQueueControl(target: target)
            }
        }
        .formStyle(.columns)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.group)
    }

    private var target: RepositoryTarget {
        .repository(repository.id)
    }
}
