import SwiftUI

struct RepositoryAuditMenu: View {
    @Environment(AppModel.self) private var model
    let target: RepositoryTarget

    var body: some View {
        ControlGroup {
            if model.isAuditing(target) {
                StopAuditButton()
            } else {
                AuditNowButton(target: target)
            }
            separator
            Menu("More Audit Options", systemImage: "chevron.down") {
                AuditNowButton(target: target)
                QueueButton(target: target)
                Divider()
                AuditWithModelMenu(target: target)
            }
            .labelStyle(.iconOnly)
            .menuIndicator(.hidden)
        }
        .fixedSize()
    }

    /// A `Divider` is drawn flat in a control group of the toolbar.
    private var separator: some View {
        Rectangle()
            .fill(.separator)
            .frame(width: 1, height: Layout.toolbarSeparatorHeight)
            .accessibilityHidden(true)
    }
}
