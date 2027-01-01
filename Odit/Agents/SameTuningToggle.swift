import SwiftUI

struct SameTuningToggle: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Toggle("Use the same model and effort for fixes", isOn: $model.usesAuditTuningForFixes)
            .toggleStyle(.checkbox)
    }
}
