import OditCore
import SwiftUI

struct UnreadableChangesView: View {
    let error: AuditError

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: Spacing.related) {
                Text("The changes of this fix cannot be read.")
                Text(error.message)
                if let details = error.details {
                    Text(verbatim: details)
                        .textSelection(.enabled)
                }
            }
        } icon: {
            Image(systemName: "exclamationmark.triangle")
        }
    }
}
