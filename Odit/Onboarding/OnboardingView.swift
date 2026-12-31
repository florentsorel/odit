import OditCore
import SwiftUI

struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismissWindow) private var dismissWindow
    @AppStorage(DefaultsKey.hasCompletedOnboarding) private var hasCompletedOnboarding = false
    @State private var step = OnboardingStep.welcome

    var body: some View {
        VStack(spacing: 0) {
            OnboardingStepContent(step: step)
                .frame(maxWidth: Layout.onboardingContentWidth)
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            Divider()
            OnboardingFooter(step: step, canContinue: canContinue, back: goBack, advance: advance)
        }
    }

    private var canContinue: Bool {
        step.canContinue(workspace: model.workspace, gitHubSignIn: model.gitHubSignIn, agents: model.agents)
    }

    private func goBack() {
        if let previous = step.previous {
            step = previous
        }
    }

    private func advance() {
        if let next = step.next {
            step = next
        } else {
            finish()
        }
    }

    private func finish() {
        hasCompletedOnboarding = true
        step = .welcome
        openWindow(id: WindowID.main)
        dismissWindow(id: WindowID.onboarding)
    }
}

#Preview {
    OnboardingView()
        .environment(AppModel.sample(isSignedInToGitHub: false))
        .frame(width: Layout.onboardingWidth, height: Layout.onboardingHeight)
}
