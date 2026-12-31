import SwiftUI

struct RepositoryCommands: Commands {
    let model: AppModel

    var body: some Commands {
        CommandMenu("Repository") {
            RepositoryMenuItems(target: .selection)
                .environment(model)
        }
    }
}
