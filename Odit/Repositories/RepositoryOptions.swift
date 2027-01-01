import OditCore
import SwiftUI

struct RepositoryOptions: View {
    @Environment(AppModel.self) private var model
    let repository: Repository

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.related) {
                choices
                Spacer()
                RepositoryQueueToggle(target: target)
            }
            VStack(alignment: .leading, spacing: Spacing.related) {
                HStack(spacing: Spacing.related) {
                    choices
                }
                RepositoryQueueToggle(target: target)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, Spacing.group)
        .padding(.vertical, Spacing.related)
    }

    @ViewBuilder private var choices: some View {
        @Bindable var model = model
        AuditModeMenu(mode: $model[modeOf: target])
        AgentTuningMenu(tuning: $model[tuningOf: target], settings: model.tuning)
        Toggle("Priority", isOn: $model[isPriority: target])
            .toggleStyle(.checkbox)
            .fixedSize()
            .disabled(repository.mode == .manual)
            .help("When the queue is empty, Odit is three times more likely to pick this repository.")
    }

    private var target: RepositoryTarget {
        .repository(repository.id)
    }
}
