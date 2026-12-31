import SwiftUI

struct OnboardingScene: Scene {
    let model: AppModel
    let isPresentedAtLaunch: Bool

    var body: some Scene {
        Window("Set Up Odit", id: WindowID.onboarding) {
            OnboardingView()
                .environment(model)
                .frame(width: Layout.onboardingWidth, height: Layout.onboardingHeight)
        }
        .windowResizability(.contentSize)
        .defaultPosition(.center)
        .defaultLaunchBehavior(isPresentedAtLaunch ? .presented : .suppressed)
        .restorationBehavior(.disabled)
    }
}
