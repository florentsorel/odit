import AppKit
import SwiftUI

struct OpenFolderMenu: View {
    let folder: URL

    var body: some View {
        Menu("Open With") {
            ForEach(applications, id: \.self) { application in
                Button {
                    open(with: application)
                } label: {
                    Text(verbatim: FileManager.default.displayName(atPath: application.path(percentEncoded: false)))
                }
            }
        }
    }

    private var applications: [URL] {
        NSWorkspace.shared.urlsForApplications(toOpen: folder)
    }

    private func open(with application: URL) {
        NSWorkspace.shared.open([folder], withApplicationAt: application, configuration: NSWorkspace.OpenConfiguration())
    }
}
