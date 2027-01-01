import OditCore
import SwiftUI

struct FixProgressView: View {
    @AppStorage(DefaultsKey.showsAuditDetails) private var showsDetails = false
    let run: FixRun

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.related) {
            FixProgressHeader(run: run)
            DisclosureGroup(isExpanded: $showsDetails) {
                AuditLog(entries: run.progress.entries, height: Layout.fixLogHeight)
            } label: {
                CurrentActivityLabel(progress: run.progress)
            }
        }
    }
}
