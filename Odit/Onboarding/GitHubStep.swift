import SwiftUI

struct GitHubStep: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            OnboardingStepHeader(
                title: "Connect to GitHub",
                subtitle: "Odit lists your organizations and reads your repositories. Nothing is pushed until you create the pull request of a fix."
            )
            GitHubConnectionView()
        }
    }
}
