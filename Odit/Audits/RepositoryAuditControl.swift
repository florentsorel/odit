import SwiftUI

struct RepositoryAuditControl: View {
    @Environment(AppModel.self) private var model
    let target: RepositoryTarget

    var body: some View {
        Group {
            if model.isAuditing(target) {
                StopAuditButton()
            } else {
                AuditNowButton(target: target)
            }
        }
        .padding(.horizontal, Spacing.related)
        .fixedSize()
    }
}
