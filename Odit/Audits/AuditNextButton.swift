import SwiftUI

struct AuditNextButton: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Button("Audit Next Repository", action: model.auditNextRepository)
            .disabled(!model.canAuditNextRepository)
    }
}
