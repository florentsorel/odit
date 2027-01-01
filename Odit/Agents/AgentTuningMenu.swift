import OditCore
import SwiftUI

struct AgentTuningMenu: View {
    @Environment(AppModel.self) private var model
    @Binding var tuning: AgentTuning
    let inherited: InheritedTuning
    @State private var isNamingModel = false

    var body: some View {
        Menu {
            AgentTuningFields(tuning: $tuning, inherited: inherited, isNamingModel: $isNamingModel)
        } label: {
            Text(verbatim: summary)
        }
        .fixedSize()
        .accessibilityLabel("Model for the Fix")
        .accessibilityValue(Text(verbatim: summary))
        .modelNameAlert(isPresented: $isNamingModel, tuning: $tuning, inherited: inherited)
    }

    private var summary: String {
        let applied = model.applied(tuning, inheriting: inherited.tuning)
        let parts = [applied.model.map(model.modelName), applied.effort?.title].compactMap(\.self)
        return parts.isEmpty ? String(localized: "Agent Default") : parts.joined(separator: " · ")
    }
}
