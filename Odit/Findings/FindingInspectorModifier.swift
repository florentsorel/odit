import OditCore
import SwiftUI

struct FindingInspectorModifier: ViewModifier {
    let findingID: Finding.ID?
    let repositoryID: Repository.ID?
    @AppStorage(DefaultsKey.isInspectorPresented) private var isPresented = true

    func body(content: Content) -> some View {
        content
            .inspector(isPresented: $isPresented) {
                FindingInspector(findingID: findingID, repositoryID: repositoryID)
                    .inspectorColumnWidth(
                        min: Layout.inspectorMinWidth,
                        ideal: Layout.inspectorIdealWidth,
                        max: Layout.inspectorMaxWidth
                    )
            }
            .toolbar {
                ToolbarItem {
                    Button("Toggle Inspector", systemImage: "sidebar.trailing", action: toggle)
                }
            }
    }

    private func toggle() {
        isPresented.toggle()
    }
}
