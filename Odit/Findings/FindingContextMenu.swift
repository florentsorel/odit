import OditCore
import SwiftUI

struct FindingContextMenu: View {
    @Environment(AppModel.self) private var model
    let findingIDs: Set<Finding.ID>

    var body: some View {
        if let id = model.findingID(for: target), let finding = model.workspace.finding(id: id) {
            ForEach(finding.status.availableActions, id: \.self) { action in
                FindingActionButton(action: action, target: target)
            }
            Divider()
        }
        DeleteFindingButton(target: target)
    }

    private var target: FindingTarget {
        .findings(findingIDs)
    }
}
