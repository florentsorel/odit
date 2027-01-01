import SwiftUI

struct GitHubStep: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            OnboardingStepHeader(
                title: "Connect to GitHub",
                subtitle: "Odit lists your organizations and reads your repositories. It never pushes: your agent does, when you ask for a fix."
            )
            GitHubConnectionView()
        }
    }
}
