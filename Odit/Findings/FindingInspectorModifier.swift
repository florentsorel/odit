import OditCore
import SwiftUI

struct FindingInspectorModifier: ViewModifier {
    @Environment(AppModel.self) private var model
    @State private var isPresented = false

    func body(content: Content) -> some View {
        content
            .inspector(isPresented: $isPresented) {
                FindingInspector(finding: finding)
                    .inspectorColumnWidth(
                        min: Layout.inspectorMinWidth,
                        ideal: Layout.inspectorIdealWidth,
                        max: Layout.inspectorMaxWidth
                    )
                    .interactiveDismissDisabled()
                    .toolbar {
                        if finding != nil {
                            ToolbarSpacer(.flexible)
                            ToolbarItem {
                                Button("Close Inspector", systemImage: "sidebar.trailing", action: close)
                            }
                        }
                    }
            }
            .onChange(of: finding?.id, followSelection)
            .onChange(of: isPresented, reopenIfNeeded)
    }

    private var finding: Finding? {
        model.selectedFindingID.flatMap { model.workspace.finding(id: $0) }
    }

    private func followSelection() {
        isPresented = finding != nil
    }

    /// SwiftUI reports the end of the closing animation as a change to `false`, even when a finding was selected
    /// meanwhile. The panel would then stay closed on a selected finding.
    private func reopenIfNeeded() {
        if !isPresented, finding != nil {
            Task { isPresented = true }
        }
    }

    private func close() {
        model.selectedFindingID = nil
    }
}
