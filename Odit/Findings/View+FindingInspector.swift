import OditCore
import SwiftUI

extension View {
    func findingInspector(for findingID: Finding.ID?) -> some View {
        modifier(FindingInspectorModifier(findingID: findingID))
    }
}
