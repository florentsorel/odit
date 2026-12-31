import SwiftUI

struct LastAuditText: View {
    let date: Date?

    var body: some View {
        if let date {
            Text(date, format: .relative(presentation: .named))
        } else {
            Text("Never")
        }
    }
}
