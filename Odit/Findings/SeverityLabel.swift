import OditCore
import SwiftUI

struct SeverityLabel: View {
    let severity: Severity

    var body: some View {
        Label {
            Text(severity.title)
        } icon: {
            Image(systemName: severity.symbolName)
                .foregroundStyle(severity.color)
        }
    }
}
