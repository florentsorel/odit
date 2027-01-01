import SwiftUI

struct StopAuditButton: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Button("Stop Audit", action: model.stopAudit)
            .disabled(model.currentAudit == nil)
    }
}
