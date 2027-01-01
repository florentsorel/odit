import OditCore
import SwiftUI

struct PastAudits: View {
    let audits: [AuditRecord]

    var body: some View {
        Section("Past Audits") {
            if audits.isEmpty {
                Text("Never audited")
                    .foregroundStyle(.secondary)
            }
            ForEach(audits) { audit in
                PastAuditRow(audit: audit)
            }
        }
    }
}
