import OditCore
import SwiftUI

struct FindingInspectorModifier: ViewModifier {
    @Environment(AppModel.self) private var model

    func body(content: Content) -> some View {
        content
            .inspector(isPresented: isPresented) {
                FindingInspector(finding: finding)
                    .inspectorColumnWidth(
                        min: Layout.inspectorMinWidth,
                        ideal: Layout.inspectorIdealWidth,
                        max: Layout.inspectorMaxWidth
                    )
            }
            .toolbar {
                if finding != nil {
                    ToolbarItem {
                        Button("Close Finding", systemImage: "sidebar.trailing", action: close)
                    }
                }
            }
    }

    private var finding: Finding? {
        model.selectedFindingID.flatMap { model.workspace.finding(id: $0) }
    }

    private var isPresented: Binding<Bool> {
        Binding {
            finding != nil
        } set: { isPresented in
            if !isPresented {
                close()
            }
        }
    }

    private func close() {
        model.selectedFindingID = nil
    }
}
