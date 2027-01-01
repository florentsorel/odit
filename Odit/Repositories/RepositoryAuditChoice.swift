import OditCore
import SwiftUI

struct RepositoryAuditChoice: View {
    @Environment(AppModel.self) private var model
    let repository: Repository

    var body: some View {
        @Bindable var model = model
        HStack(spacing: Spacing.group) {
            AuditModePicker(mode: $model[modeOf: target])
                .pickerStyle(.segmented)
                .fixedSize()
                .help(Text(repository.mode.explanation))
            if repository.mode == .automatic {
                Toggle("Pick more often", isOn: $model[isPriority: target])
                    .toggleStyle(.switch)
                    .controlSize(.mini)
                    .fixedSize()
                    .help("When the queue is empty, Odit is three times more likely to pick this repository.")
            }
        }
    }

    private var target: RepositoryTarget {
        .repository(repository.id)
    }
}
