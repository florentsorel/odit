import OditCore
import SwiftUI

struct PastAudits: View {
    let audits: [PastAudit]

    var body: some View {
        Section("Past Audits") {
            if audits.isEmpty {
                Text("Never audited")
                    .foregroundStyle(.secondary)
            }
            ForEach(audits) { audit in
                switch audit {
                case .finished(let audit): PastAuditRow(audit: audit)
                case .failed(let audit): FailedAuditRow(audit: audit)
                }
            }
        }
    }
}
