import SwiftUI

struct RepositoryAuditMenu: View {
    @Environment(AppModel.self) private var model
    let target: RepositoryTarget

    var body: some View {
        Menu {
            AuditNowButton(target: target)
            QueueButton(target: target)
            Divider()
            AuditWithModelMenu(target: target)
        } label: {
            Text(isAuditing ? "Stop Audit" : "Audit Now")
        } primaryAction: {
            performMainAction()
        }
        .menuIndicator(.visible)
        .fixedSize()
    }

    private var isAuditing: Bool {
        model.isAuditing(target)
    }

    private func performMainAction() {
        if isAuditing {
            model.stopAudit()
        } else {
            model.auditNow(target)
        }
    }
}
