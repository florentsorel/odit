import OditCore
import SwiftUI

extension View {
    func findingInspector(for findingID: Finding.ID?, in repositoryID: Repository.ID? = nil) -> some View {
        modifier(FindingInspectorModifier(findingID: findingID, repositoryID: repositoryID))
    }
}
