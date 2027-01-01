import SwiftUI

struct WelcomeStep: View {
    var body: some View {
        VStack(spacing: Spacing.section) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: Layout.welcomeIconSize, height: Layout.welcomeIconSize)
                .accessibilityHidden(true)
            VStack(spacing: Spacing.related) {
                Text("Welcome to Odit")
                    .font(.largeTitle)
                    .bold()
                Text("Odit audits your repositories and your production, and lists what could be improved. You decide what happens next.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: Layout.welcomeTextWidth)
            }
            WelcomeFeatures()
                .padding(.top, Spacing.related)
        }
    }
}
