import OditCore
import SwiftUI

struct AgentTuningForm: View {
    @Binding var tuning: AgentTuning
    let inherited: InheritedTuning
    @State private var isNamingModel = false

    var body: some View {
        Form {
            AgentTuningFields(tuning: $tuning, inherited: inherited, isNamingModel: $isNamingModel)
        }
        .formStyle(.columns)
        .fixedSize()
        .modelNameAlert(isPresented: $isNamingModel, tuning: $tuning, inherited: inherited)
    }
}
