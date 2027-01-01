import OditCore
import SwiftUI

struct FindingInspector: View {
    let finding: Finding?

    var body: some View {
        if let finding {
            FindingDetail(finding: finding)
        }
    }
}
