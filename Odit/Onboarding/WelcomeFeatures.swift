import SwiftUI

struct WelcomeFeatures: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            Label("It reads code and logs. It never writes to them.", systemImage: "eye")
            Label("You choose the repositories it audits.", systemImage: "checklist")
            Label("It works with the coding agent you already use.", systemImage: "terminal")
            Label("It runs from the menu bar, at the pace you set.", systemImage: "menubar.rectangle")
        }
        .labelStyle(FeatureLabelStyle())
    }
}
