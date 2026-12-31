import SwiftUI

struct AgentSettingsPane: View {
    var body: some View {
        VStack(alignment: .leading) {
            AgentPicker()
            Text("The next audits and fixes use this agent. Audits already done are kept.")
                .foregroundStyle(.secondary)
                .padding(.top)
        }
        .fixedSize(horizontal: false, vertical: true)
        .scenePadding()
    }
}
