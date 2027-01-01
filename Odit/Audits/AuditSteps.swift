import OditCore
import SwiftUI

struct AuditSteps: View {
    let progress: AuditProgress

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.group) {
            ForEach(AuditProgress.Step.allCases, id: \.self) { step in
                AuditStepLabel(step: step, progress: progress)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}
