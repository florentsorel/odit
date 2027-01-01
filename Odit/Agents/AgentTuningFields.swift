import OditCore
import SwiftUI

struct AgentTuningFields: View {
    @Environment(AppModel.self) private var model
    @Binding var tuning: AgentTuning
    var settings: AgentTuning?

    var body: some View {
        AgentModelPicker(modelID: modelID, settings: settings)
        if !efforts.isEmpty {
            AgentEffortPicker(effort: $tuning.effort, efforts: efforts, settings: settings)
        }
    }

    private var efforts: [AgentEffort] {
        model.efforts(forModel: tuning.model ?? settings?.model)
    }

    private var modelID: Binding<AgentModel.ID?> {
        Binding {
            tuning.model
        } set: { newModel in
            let newEfforts = model.efforts(forModel: newModel ?? settings?.model)
            tuning = AgentTuning(model: newModel, effort: tuning.effort).keepingEffort(among: newEfforts)
        }
    }
}
