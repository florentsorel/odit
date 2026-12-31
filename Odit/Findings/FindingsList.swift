import OditCore
import SwiftUI

struct FindingsList: View {
    let findings: [Finding]
    let showsRepository: Bool
    let isSearching: Bool
    @Binding var selection: Finding.ID?

    var body: some View {
        List(findings, selection: $selection) { finding in
            FindingRow(finding: finding, showsRepository: showsRepository)
        }
        .contextMenu(forSelectionType: Finding.ID.self) { ids in
            if let id = ids.first {
                FindingContextMenu(findingID: id)
            }
        }
        .overlay {
            if findings.isEmpty {
                if isSearching {
                    ContentUnavailableView.search
                } else {
                    ContentUnavailableView(
                        "No Findings",
                        systemImage: "checkmark.seal",
                        description: Text("Odit adds findings here after each audit.")
                    )
                }
            }
        }
    }
}
