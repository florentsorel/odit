import OditCore
import SwiftUI

struct FindingCommands: Commands {
    let model: AppModel

    var body: some Commands {
        CommandMenu("Finding") {
            ForEach(FindingAction.menuGroups, id: \.self) { group in
                ForEach(group, id: \.self) { action in
                    FindingActionButton(action: action, target: .selection)
                        .keyboardShortcut(Shortcuts.shortcut(for: action))
                }
                Divider()
            }
            .environment(model)
            DeleteFindingButton(target: .selection)
                .keyboardShortcut(Shortcuts.deleteFinding)
                .environment(model)
        }
    }
}
