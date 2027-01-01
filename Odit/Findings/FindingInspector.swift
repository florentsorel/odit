import OditCore
import SwiftUI

struct FindingInspector: View {
    let findings: [Finding]

    var body: some View {
        if findings.count > 1 {
            FindingSelectionSummary(count: findings.count)
        } else if let finding = findings.first {
            FindingDetail(finding: finding)
        }
    }
}
