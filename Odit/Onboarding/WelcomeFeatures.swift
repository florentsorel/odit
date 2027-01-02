import SwiftUI

struct WelcomeFeatures: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            Label("An audit only reads the code. It never changes it.", systemImage: "eye")
            Label("You choose the repositories it audits.", systemImage: "checklist")
            Label("It works with the coding agent you already use, and on its plan.", systemImage: "terminal")
            Label("It runs from the menu bar, at the pace you set.", systemImage: "menubar.rectangle")
        }
        .labelStyle(FeatureLabelStyle())
    }
}
