import SwiftUI

struct UnsupportedAgentNotice: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        if !model.canAgentAudit {
            HStack(spacing: Spacing.related) {
                Label("\(model.selectedAgentID) cannot audit yet.", systemImage: "info.circle")
                Spacer()
                OpenSettingsButton(title: "Change Agent…", tab: .agent)
            }
            .padding(.horizontal, Spacing.group)
            .padding(.top, Spacing.group)
            .padding(.bottom, Spacing.related)
        }
    }
}
