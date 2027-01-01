import SwiftUI

struct AgentSettingsPane: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Spacing.group) {
            AgentPicker()
            Form {
                AgentTuningFields(tuning: $model.tuning)
            }
            .formStyle(.columns)
            Text("The next audits and fixes use this agent. A repository can have its own model and effort, on its page.")
                .foregroundStyle(.secondary)
        }
        .fixedSize(horizontal: false, vertical: true)
        .scenePadding()
    }
}
