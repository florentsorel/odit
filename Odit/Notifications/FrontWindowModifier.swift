import SwiftUI

struct FrontWindowModifier: ViewModifier {
    @Environment(AppModel.self) private var model
    @Environment(\.appearsActive) private var appearsActive
    let window: AppWindow

    func body(content: Content) -> some View {
        content
            .onChange(of: appearsActive, initial: true, follow)
            .onDisappear(perform: leave)
    }

    private func follow() {
        model.windowDidChange(window, isInFront: appearsActive)
    }

    private func leave() {
        model.windowDidChange(window, isInFront: false)
    }
}

extension View {
    func followsFront(as window: AppWindow) -> some View {
        modifier(FrontWindowModifier(window: window))
    }
}
