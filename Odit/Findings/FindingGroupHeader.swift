import OditCore
import SwiftUI

struct FindingGroupHeader: View {
    let group: FindingGroup

    var body: some View {
        HStack {
            Text(group.kind.title)
            Spacer()
            Text(group.findings.count, format: .number)
                .monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }
}
