import SwiftUI

struct RepositoryCommands: Commands {
    let model: AppModel

    var body: some Commands {
        CommandMenu("Repository") {
            Group {
                RepositoryMenuItems(target: .selection)
                Divider()
                OpenSettingsButton(title: "Choose Repositories…", tab: .repositories)
                    .keyboardShortcut(Shortcuts.chooseRepositories)
            }
            .environment(model)
        }
    }
}
