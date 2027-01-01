import OditCore
import SwiftUI

struct AgentPicker: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Spacing.group) {
            GroupBox {
                Picker("Agent", selection: $model.selectedAgentID) {
                    ForEach(model.agents) { agent in
                        AgentChoiceLabel(agent: agent)
                            .selectionDisabled(!agent.isInstalled)
                            .tag(agent.id)
                    }
                }
                .pickerStyle(.radioGroup)
                .labelsHidden()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Spacing.group)
            }
            AgentAuditWarning()
        }
    }
}
