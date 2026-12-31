import OditCore
import SwiftUI

struct AuditModePicker: View {
    @Binding var mode: AuditMode

    var body: some View {
        Picker("Audit", selection: $mode) {
            ForEach(AuditMode.allCases) { mode in
                Text(mode.title).tag(mode)
            }
        }
    }
}
