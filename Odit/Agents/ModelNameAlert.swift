import OditCore
import SwiftUI

struct ModelNameAlert: ViewModifier {
    @Environment(AppModel.self) private var model
    @Binding var isPresented: Bool
    @Binding var tuning: AgentTuning
    let settings: AgentTuning?
    @State private var typedName = ""

    func body(content: Content) -> some View {
        content
            .alert("Model Name", isPresented: $isPresented) {
                TextField("Model name", text: $typedName)
                Button("Use Model", action: useTypedName)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Type the name as the agent expects it after --model.")
            }
    }

    private func useTypedName() {
        let name = typedName.trimmingCharacters(in: .whitespaces)
        if !name.isEmpty {
            tuning = model.changing(tuning, toModel: name, settings: settings)
        }
        typedName = ""
    }
}

extension View {
    func modelNameAlert(
        isPresented: Binding<Bool>,
        tuning: Binding<AgentTuning>,
        settings: AgentTuning? = nil
    ) -> some View {
        modifier(ModelNameAlert(isPresented: isPresented, tuning: tuning, settings: settings))
    }
}
