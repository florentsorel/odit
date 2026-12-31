import OditCore
import SwiftUI

struct AgentChoiceLabel: View {
    let agent: Agent

    var body: some View {
        VStack(alignment: .leading) {
            Text(verbatim: agent.id)
                .font(.headline)
            Text(agent.detail)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, Layout.rowVerticalPadding)
    }
}
