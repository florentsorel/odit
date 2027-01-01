import OditCore
import SwiftUI

struct FindingContextMenu: View {
    @Environment(AppModel.self) private var model
    let findingID: Finding.ID

    var body: some View {
        if let finding = model.workspace.finding(id: findingID) {
            ForEach(finding.status.availableActions, id: \.self) { action in
                FindingActionButton(action: action, target: .finding(findingID))
            }
            Divider()
            DeleteFindingButton(target: .finding(findingID))
        }
    }
}
