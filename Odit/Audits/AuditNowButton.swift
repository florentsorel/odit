import SwiftUI

struct AuditNowButton: View {
    @Environment(AppModel.self) private var model
    let target: RepositoryTarget

    var body: some View {
        Button("Audit Now", action: auditNow)
            .disabled(!model.canAudit(target))
    }

    private func auditNow() {
        model.auditNow(target)
    }
}
