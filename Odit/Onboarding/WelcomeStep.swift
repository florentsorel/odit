import SwiftUI

struct WelcomeStep: View {
    var body: some View {
        VStack {
            Image(systemName: "checklist")
                .font(.largeTitle)
                .imageScale(.large)
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
                .padding(.bottom)
            Text("Welcome to Odit")
                .font(.largeTitle)
                .bold()
            Text("Odit audits your repositories and your production, and lists what could be improved. You decide what happens next.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.bottom)
            VStack(alignment: .leading) {
                Label("It reads code and logs. It never writes to them.", systemImage: "eye")
                Label("You choose the repositories it audits.", systemImage: "checklist")
                Label("It works with the coding agent you already use.", systemImage: "terminal")
                Label("It runs from the menu bar, at the pace you set.", systemImage: "menubar.rectangle")
            }
        }
    }
}
