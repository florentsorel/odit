import OditCore
import SwiftUI

struct FindingFixTuning: View {
    @Environment(AppModel.self) private var model
    let finding: Finding

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Spacing.related) {
            Text("Model for the Fix")
                .font(.headline)
            AgentTuningForm(tuning: $model[fixTuningOf: finding.id], inherited: model.inheritedFixTuning(of: finding))
        }
    }
}
