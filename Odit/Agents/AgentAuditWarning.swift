import SwiftUI

struct AgentAuditWarning: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        if !model.canAgentAudit, !model.selectedAgentID.isEmpty {
            Label {
                Text("\(model.selectedAgentID) cannot audit yet. No audit can start until you choose another agent.")
                    .fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
            }
        }
    }
}
