import SwiftUI

struct OrganizationsStep: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.group) {
            OnboardingStepHeader(
                title: "Choose organizations",
                subtitle: "Odit offers the repositories of the organizations you choose. You can change this in Settings."
            )
            OrganizationChoiceList()
            OrganizationAccessControl()
        }
    }
}
