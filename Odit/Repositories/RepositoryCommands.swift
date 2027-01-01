import SwiftUI

struct RepositoryCommands: Commands {
    let model: AppModel

    var body: some Commands {
        CommandMenu("Repository") {
            Group {
                RepositoryMenuItems(target: .selection)
                Divider()
                ShowRepositoriesButton()
            }
            .environment(model)
        }
    }
}
