import SwiftUI

struct AgentStep: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            OnboardingStepHeader(
                title: "Choose your agent",
                subtitle: "The agent reads the code during audits and writes the fixes you ask for. Odit uses the account it is already signed in to."
            )
            AgentPicker()
            GitHubCommandLineLabel()
        }
    }
}
