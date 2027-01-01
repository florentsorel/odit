import OditCore
import SwiftUI

struct FindingsList: View {
    @Environment(AppModel.self) private var model
    let groups: [FindingGroup]
    let showsRepository: Bool
    let emptyReason: NoFindingsView.Reason
    @Binding var selection: Set<Finding.ID>

    var body: some View {
        List(selection: $selection) {
            if groups.map(\.kind) == [.open] {
                rows(groups[0].findings)
            } else {
                ForEach(groups) { group in
                    Section {
                        rows(group.findings)
                    } header: {
                        FindingGroupHeader(group: group)
                    }
                }
            }
        }
        .contextMenu(forSelectionType: Finding.ID.self) { ids in
            if !ids.isEmpty {
                FindingContextMenu(findingIDs: ids)
            }
        }
        .onDeleteCommand(perform: requestDeletion)
        .overlay {
            if groups.isEmpty {
                NoFindingsView(reason: emptyReason)
            }
        }
    }

    private func rows(_ findings: [Finding]) -> some View {
        ForEach(findings) { finding in
            FindingRow(finding: finding, showsRepository: showsRepository)
        }
    }

    private func requestDeletion() {
        model.requestDeletion(of: .selection)
    }
}
