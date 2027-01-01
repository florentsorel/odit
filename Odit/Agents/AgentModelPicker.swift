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
    @State private var isNamingModel = false
    @State private var typedName = ""

    var body: some View {
        Picker("Model", selection: choice) {
            InheritedChoiceLabel(isInSettings: settings == nil, value: settings?.model.map(name))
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
        .alert("Model Name", isPresented: $isNamingModel) {
            TextField("Model name", text: $typedName)
            Button("Use Model", action: useTypedName)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Type the name as the agent expects it after --model.")
        }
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

    private func name(of id: AgentModel.ID) -> String {
        model.selectedAgentModels.first { $0.id == id }?.name ?? id
    }

    private func isListed(_ id: AgentModel.ID) -> Bool {
        model.selectedAgentModels.contains { $0.id == id }
    }

    private func useTypedName() {
        let name = typedName.trimmingCharacters(in: .whitespaces)
        if !name.isEmpty {
            modelID = name
        }
        typedName = ""
    }
}
