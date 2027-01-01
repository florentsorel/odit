import OditCore
import SwiftUI

struct AgentTuningFields: View {
    @Environment(AppModel.self) private var model
    @Binding var tuning: AgentTuning
    var settings: AgentTuning?
    @Binding var isNamingModel: Bool

    var body: some View {
        AgentModelPicker(modelID: modelID, settings: settings, isNamingModel: $isNamingModel)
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
            tuning = model.changing(tuning, toModel: newModel, settings: settings)
        }
    }
}
