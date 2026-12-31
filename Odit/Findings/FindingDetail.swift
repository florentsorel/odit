import OditCore
import SwiftUI

struct FindingDetail: View {
    let finding: Finding

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                FindingHeader(finding: finding)
                FindingScores(finding: finding)
                FindingTextSection(title: "Proof", text: finding.proof)
                FindingTextSection(title: "Suggested fix", text: finding.fix)
                if finding.status == .rejected {
                    FindingTextSection(title: "Reason for rejection", text: finding.rejectionReason)
                }
                FindingActions(finding: finding)
                    .padding(.top)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
    }
}

#Preview {
    FindingDetail(finding: AppModel.sample().workspace.findings(matching: .toTriage)[0])
        .environment(AppModel.sample())
        .frame(width: Layout.inspectorIdealWidth)
}
