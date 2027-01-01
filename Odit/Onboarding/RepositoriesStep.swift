import SwiftUI

struct RepositoriesStep: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            OnboardingStepHeader(
                title: "Choose repositories",
                subtitle: "Automatic: Odit picks the repository by itself, at random. Manual: only when you ask."
            )
            RepositoryChooser()
        }
    }
}
