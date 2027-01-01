import OditCore
import SwiftUI

struct FindingActionButton: View {
    @Environment(AppModel.self) private var model
    let action: FindingAction
    let target: FindingTarget

    var body: some View {
        Button(role: action.role, action: perform) {
            Label {
                Text(action.title(agentName: model.selectedAgentID))
            } icon: {
                Image(systemName: action.symbolName)
            }
        }
        .disabled(!isAvailable)
    }

    private var isAvailable: Bool {
        guard let id = model.findingID(for: target), let finding = model.workspace.finding(id: id) else {
            return false
        }
        return action.isSupported && !model.busyFindingIDs.contains(id) && finding.status.availableActions.contains(action)
            && (action != .fixLocally || model.canStartFix)
    }

    private func perform() {
        model.perform(action, on: target)
    }
}
