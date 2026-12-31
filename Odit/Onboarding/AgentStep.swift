import SwiftUI

struct AgentStep: View {
    var body: some View {
        VStack(alignment: .leading) {
            OnboardingStepHeader(
                title: "Choose your agent",
                subtitle: "The agent reads the code during audits and writes the fixes you ask for. Odit uses the ones already signed in on this Mac."
            )
            AgentPicker()
            Label("Opening a pull request also needs the GitHub CLI. Odit found it on this Mac.", systemImage: "checkmark.circle")
                .foregroundStyle(.secondary)
                .padding(.top)
        }
    }
}
