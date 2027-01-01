import SwiftUI

struct FindingSelectionSummary: View {
    let count: Int

    var body: some View {
        ContentUnavailableView {
            Label("\(count) Findings Selected", systemImage: "checklist")
        } actions: {
            DeleteFindingButton(target: .selection)
                .labelStyle(.titleOnly)
        }
    }
}
