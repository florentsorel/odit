import SwiftUI

struct AgentStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Spacing.group) {
            OnboardingStepHeader(
                title: "Choose your agent",
                subtitle: "The agent reads the code during audits and writes the fixes you ask for. It sends what it reads to its provider, with the account it is already signed in to."
            )
            AgentPicker()
            Grid(alignment: .leading, horizontalSpacing: Spacing.group, verticalSpacing: Spacing.related) {
                AgentTuningRow(title: "Audits", tuning: $model.tuning)
                GridRow {
                    Color.clear
                        .gridCellUnsizedAxes([.horizontal, .vertical])
                    SameTuningToggle()
                }
                if !model.usesAuditTuningForFixes {
                    AgentTuningRow(title: "Fixes", tuning: $model.fixTuning)
                }
            }
            GitHubCommandLineLabel()
        }
    }
}
