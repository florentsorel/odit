import OditCore
import SwiftUI

struct AuditModeMenu: View {
    @Binding var mode: AuditMode

    var body: some View {
        Menu {
            AuditModePicker(mode: $mode)
                .pickerStyle(.inline)
                .labelsHidden()
        } label: {
            Text("Audit: \(String(localized: mode.title))")
        }
        .fixedSize()
        .help(Text(mode.explanation))
    }
}
