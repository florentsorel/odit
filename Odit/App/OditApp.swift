import SwiftUI

@main
struct OditApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate
    @AppStorage(DefaultsKey.hasCompletedOnboarding) private var hasCompletedOnboarding = false
    @State private var model = AppModel.live()

    var body: some Scene {
        MainScene(model: model, isPresentedAtLaunch: hasCompletedOnboarding)
        OnboardingScene(model: model, isPresentedAtLaunch: !hasCompletedOnboarding)
        FixScene(model: model)
        ReviewsScene(model: model)

        MenuBarExtra("Odit", image: .menuBarIcon) {
            MenuBarContent()
                .environment(model)
        }

        Settings {
            SettingsView()
                .environment(model)
        }
    }
}
