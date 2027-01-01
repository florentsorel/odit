import SwiftUI

struct AgentTuningSettings: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Spacing.related) {
            Text("Audits")
                .font(.headline)
            AgentTuningForm(tuning: $model.tuning, inherited: .agentDefault)
        }
        .task(id: model.selectedAgentID, model.reloadSelectedAgentModels)
        VStack(alignment: .leading, spacing: Spacing.related) {
            Text("Fixes")
                .font(.headline)
            SameTuningToggle()
            if !model.usesAuditTuningForFixes {
                AgentTuningForm(tuning: $model.fixTuning, inherited: .agentDefault)
            }
            CoAuthorToggle()
        }
    }
}
