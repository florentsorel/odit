import OditCore
import SwiftUI

struct AgentModelPicker: View {
    private enum Choice: Hashable {
        case inherited
        case model(AgentModel.ID)
        case other
    }

    @Environment(AppModel.self) private var model
    @Binding var modelID: AgentModel.ID?
    let settings: AgentTuning?
    @Binding var isNamingModel: Bool

    var body: some View {
        Picker("Model", selection: choice) {
            InheritedChoiceLabel(isInSettings: settings == nil, value: settings?.model.map(model.modelName))
                .tag(Choice.inherited)
            Divider()
            ForEach(model.selectedAgentModels) { model in
                Text(verbatim: model.name)
                    .tag(Choice.model(model.id))
            }
            if let modelID, !isListed(modelID) {
                Text(verbatim: modelID)
                    .tag(Choice.model(modelID))
            }
            Divider()
            Text("Other…")
                .tag(Choice.other)
        }
        .fixedSize()
    }

    private var choice: Binding<Choice> {
        Binding {
            modelID.map(Choice.model) ?? .inherited
        } set: { newChoice in
            switch newChoice {
            case .inherited: modelID = nil
            case .model(let id): modelID = id
            case .other: isNamingModel = true
            }
        }
    }

    private func isListed(_ id: AgentModel.ID) -> Bool {
        model.selectedAgentModels.contains { $0.id == id }
    }
}
