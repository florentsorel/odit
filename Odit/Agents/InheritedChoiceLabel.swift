import SwiftUI

struct InheritedChoiceLabel: View {
    let isInSettings: Bool
    let value: String?

    var body: some View {
        if isInSettings {
            Text("Chosen by the Agent")
        } else if let value {
            Text("Same as Settings (\(value))")
        } else {
            Text("Same as Settings")
        }
    }
}
