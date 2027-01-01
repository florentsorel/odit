import OditCore
import SwiftUI

struct AgentEffortPicker: View {
    @Binding var effort: AgentEffort?
    let efforts: [AgentEffort]
    let settings: AgentTuning?

    var body: some View {
        Picker("Effort", selection: $effort) {
            InheritedChoiceLabel(isInSettings: settings == nil, value: inheritedEffort?.title)
                .tag(AgentEffort?.none)
            Divider()
            ForEach(efforts, id: \.self) { effort in
                Text(verbatim: effort.title)
                    .tag(AgentEffort?.some(effort))
            }
        }
        .fixedSize()
    }

    private var inheritedEffort: AgentEffort? {
        settings?.keepingEffort(among: efforts).effort
    }
}
