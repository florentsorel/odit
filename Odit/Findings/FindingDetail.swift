import OditCore
import SwiftUI

struct FindingDetail: View {
    let finding: Finding

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.section) {
                FindingHeader(finding: finding)
                FindingScores(finding: finding)
                FindingTextSection(title: "Proof", text: finding.proof)
                FindingTextSection(title: "Suggested fix", text: finding.fix)
                if finding.status == .rejected {
                    FindingTextSection(title: "Reason for rejection", text: finding.rejectionReason)
                }
                if finding.status.availableActions.contains(.fixLocally) {
                    FindingFixTuning(finding: finding)
                }
                FindingActions(finding: finding)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Spacing.group)
        }
    }
}

#Preview {
    FindingDetail(finding: AppModel.sample().workspace.findings(matching: .toTriage)[0])
        .environment(AppModel.sample())
        .frame(width: Layout.inspectorIdealWidth)
}
