import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct OpenFolderMenu: View {
    let folder: URL

    var body: some View {
        Menu {
            ForEach(editors, id: \.self) { editor in
                Button {
                    open(with: editor)
                } label: {
                    Text(verbatim: FileManager.default.displayName(atPath: editor.path(percentEncoded: false)))
                }
            }
            Divider()
            Button("Show in Finder", action: showInFinder)
        } label: {
            ToolbarMenuLabel(title: Text("Open With"))
        }
        .menuIndicator(.hidden)
    }

    /// Many apps say that they open folders, such as music taggers. An editor opens text too.
    private var editors: [URL] {
        let textApplications = Set(NSWorkspace.shared.urlsForApplications(toOpen: .plainText))
        return NSWorkspace.shared.urlsForApplications(toOpen: folder).filter(textApplications.contains)
    }

    private func open(with editor: URL) {
        NSWorkspace.shared.open([folder], withApplicationAt: editor, configuration: NSWorkspace.OpenConfiguration())
    }

    private func showInFinder() {
        NSWorkspace.shared.activateFileViewerSelecting([folder])
    }
}
