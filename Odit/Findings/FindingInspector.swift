import OditCore
import SwiftUI

struct FindingInspector: View {
    @Environment(AppModel.self) private var model
    let findingID: Finding.ID?

    var body: some View {
        if let findingID, let finding = model.workspace.finding(id: findingID) {
            FindingDetail(finding: finding)
        } else {
            ContentUnavailableView(
                "No Finding Selected",
                systemImage: "doc.text.magnifyingglass",
                description: Text("Select a finding to see its proof and decide what to do.")
            )
        }
    }
}
