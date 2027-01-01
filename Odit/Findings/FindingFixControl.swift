import OditCore
import SwiftUI

struct FindingFixControl: View {
    @Environment(AppModel.self) private var model
    let finding: Finding

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.related) {
                fixButton
                tuningMenu
            }
            VStack(alignment: .leading, spacing: Spacing.related) {
                HStack(spacing: Spacing.related) {
                    Text("Model for the Fix")
                    tuningMenu
                }
                fixButton
            }
        }
        if !model.canAgentFix {
            Text("\(model.selectedAgentID) cannot write a fix yet. Choose another agent in Settings.")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }

    private var fixButton: some View {
        FindingActionButton(action: .fixLocally, target: .finding(finding.id))
            .buttonStyle(.borderedProminent)
    }

    private var tuningMenu: some View {
        @Bindable var model = model
        return AgentTuningMenu(tuning: $model[fixTuningOf: finding.id], inherited: model.inheritedFixTuning(of: finding))
    }
}
