import OditCore
import SwiftUI

struct AgentEffortPicker: View {
    @Binding var effort: AgentEffort?
    let efforts: [AgentEffort]
    let inherited: InheritedTuning

    var body: some View {
        Picker("Effort", selection: $effort) {
            Text(inherited.title(value: inheritedEffort?.title))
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
        inherited.tuning.keepingEffort(among: efforts).effort
    }
}
