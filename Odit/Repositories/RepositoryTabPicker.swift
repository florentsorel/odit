import OditCore
import SwiftUI

struct RepositoryTabPicker: View {
    @Binding var tab: RepositoryTab
    let findingCount: Int

    var body: some View {
        Picker("Section", selection: $tab) {
            Text("Findings (\(findingCount))").tag(RepositoryTab.findings)
            Text("Audits").tag(RepositoryTab.audits)
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .fixedSize()
    }
}
