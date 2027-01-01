import SwiftUI

@main
struct OditApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate
    @AppStorage(DefaultsKey.hasCompletedOnboarding) private var hasCompletedOnboarding = false
    @State private var model = AppModel.live()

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
