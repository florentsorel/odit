import OditCore
import SwiftUI

struct AgentTuningMenu: View {
    @Environment(AppModel.self) private var model
    @Binding var tuning: AgentTuning
    let settings: AgentTuning
    @State private var isNamingModel = false

    var body: some View {
        Menu {
            AgentTuningFields(tuning: $tuning, settings: settings, isNamingModel: $isNamingModel)
        } label: {
            Text(verbatim: summary)
        }
        .fixedSize()
        .help("Model and effort for this repository")
        .modelNameAlert(isPresented: $isNamingModel, tuning: $tuning, settings: settings)
    }

    private var summary: String {
        let applied = model.applied(tuning.completed(by: settings))
        let parts = [applied.model.map(model.modelName), applied.effort?.title].compactMap(\.self)
        return parts.isEmpty ? String(localized: "Agent Default") : parts.joined(separator: " · ")
    }
}
