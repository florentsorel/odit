import SwiftUI

@main
struct OditApp: App {
    @AppStorage(DefaultsKey.hasCompletedOnboarding) private var hasCompletedOnboarding = false
    @State private var model = AppModel.sample(
        isSignedInToGitHub: UserDefaults.standard.bool(forKey: DefaultsKey.hasCompletedOnboarding)
    )

    var body: some Scene {
        MainScene(model: model, isPresentedAtLaunch: hasCompletedOnboarding)
        OnboardingScene(model: model, isPresentedAtLaunch: !hasCompletedOnboarding)

        MenuBarExtra("Odit", systemImage: "checklist") {
            MenuBarContent()
                .environment(model)
        }

        Settings {
            SettingsView()
                .environment(model)
        }
    }
}
