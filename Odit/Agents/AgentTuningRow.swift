import OditCore
import SwiftUI

struct AgentTuningRow: View {
    let title: LocalizedStringResource
    @Binding var tuning: AgentTuning
    @State private var isNamingModel = false

    var body: some View {
        GridRow {
            Text(title)
                .font(.headline)
            HStack(spacing: Spacing.section) {
                AgentTuningFields(tuning: $tuning, inherited: .agentDefault, isNamingModel: $isNamingModel)
            }
            .fixedSize()
            .modelNameAlert(isPresented: $isNamingModel, tuning: $tuning, inherited: .agentDefault)
        }
    }
}
