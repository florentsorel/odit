import OditCore
import SwiftUI

struct RepositoryOptions: View {
    @Environment(AppModel.self) private var model
    let repository: Repository

    var body: some View {
        ViewThatFits(in: .horizontal) {
            bar(queueLabelStyle: .titleOnly)
            bar(queueLabelStyle: .iconOnly)
        }
        .padding(.horizontal, Spacing.group)
        .padding(.vertical, Spacing.related)
    }

    private func bar(queueLabelStyle: some LabelStyle) -> some View {
        @Bindable var model = model
        return HStack(spacing: Spacing.related) {
            AuditModePicker(mode: $model[modeOf: target])
                .pickerStyle(.menu)
                .labelsHidden()
                .fixedSize()
                .help(Text(repository.mode.explanation))
            AgentTuningMenu(tuning: $model[tuningOf: target], settings: model.tuning)
            RepositoryPriorityToggle(isPriority: $model[isPriority: target])
                .disabled(repository.mode == .manual)
            Spacer()
            RepositoryQueueToggle(target: target)
                .labelStyle(queueLabelStyle)
        }
    }

    private var target: RepositoryTarget {
        .repository(repository.id)
    }
}
