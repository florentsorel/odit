import SwiftUI

struct AgentStep: View {
    @Environment(AppModel.self) private var model
    @State private var isNamingModel = false

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Spacing.group) {
            OnboardingStepHeader(
                title: "Choose your agent",
                subtitle: "The agent reads the code during audits and writes the fixes you ask for. Odit uses the account it is already signed in to."
            )
            AgentPicker()
            HStack(spacing: Spacing.section) {
                AgentTuningFields(tuning: $model.tuning, inherited: .agentDefault, isNamingModel: $isNamingModel)
            }
            .fixedSize()
            .modelNameAlert(isPresented: $isNamingModel, tuning: $model.tuning, inherited: .agentDefault)
            GitHubCommandLineLabel()
        }
    }
}
