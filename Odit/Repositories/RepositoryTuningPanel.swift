import OditCore
import SwiftUI

struct RepositoryTuningPanel: View {
    @Environment(AppModel.self) private var model
    let target: RepositoryTarget

    var body: some View {
        @Bindable var model = model
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.group) {
                VStack(alignment: .leading, spacing: Spacing.tight) {
                    Text("Model for the Audits")
                        .font(.headline)
                    Text("Used each time \(model.selectedAgentID) audits this repository.")
                        .foregroundStyle(.secondary)
                }
                AgentTuningForm(tuning: $model[tuningOf: target], inherited: .settings(model.tuning))
                Divider()
                Text("Select a finding to see its proof, decide what to do and choose the model for its fix.")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Spacing.group)
        }
    }
}
