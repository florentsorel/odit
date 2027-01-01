import OditCore
import SwiftUI

struct AgentTuningFields: View {
    @Environment(AppModel.self) private var model
    @Binding var tuning: AgentTuning
    let inherited: InheritedTuning
    @Binding var isNamingModel: Bool

    var body: some View {
        AgentModelPicker(modelID: modelID, inherited: inherited, isNamingModel: $isNamingModel)
        if !efforts.isEmpty {
            AgentEffortPicker(effort: $tuning.effort, efforts: efforts, inherited: inherited)
        }
    }

    private var efforts: [AgentEffort] {
        model.efforts(forModel: tuning.model ?? inherited.tuning.model)
    }

    private var modelID: Binding<AgentModel.ID?> {
        Binding {
            tuning.model
        } set: { newModel in
            tuning = model.changing(tuning, toModel: newModel, inherited: inherited.tuning)
        }
    }
}
