import OditCore
import SwiftUI

struct AuditLog: View {
    let entries: [AuditProgress.Entry]
    var height = Layout.auditLogHeight

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Spacing.related) {
                ForEach(entries) { entry in
                    AuditLogRow(content: entry.content)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .defaultScrollAnchor(.bottom)
        .defaultScrollAnchor(.top, for: .alignment)
        .frame(height: height)
    }
}
