import SwiftUI

struct RepositoryAuditMenu: View {
    @Environment(AppModel.self) private var model
    let target: RepositoryTarget

    var body: some View {
        menu
            .menuIndicator(.visible)
            .fixedSize()
    }

    /// The main action of a menu cannot be disabled on its own. Without it, a click opens the menu, where Audit Now is
    /// disabled.
    @ViewBuilder private var menu: some View {
        if model.isAuditing(target) {
            Menu("Stop Audit") { items } primaryAction: { model.stopAudit() }
        } else if model.canAudit(target) {
            Menu("Audit Now") { items } primaryAction: { model.auditNow(target) }
        } else {
            Menu("Audit Now") { items }
        }
    }

    @ViewBuilder private var items: some View {
        AuditNowButton(target: target)
        QueueButton(target: target)
        Divider()
        AuditWithModelMenu(target: target)
    }
}
