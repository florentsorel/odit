import OditCore

/// Workaround: SwiftUI rebuilds menu bar items lazily, so an item built with the identifier of the selected
/// finding can still run after the selection changed. A command carries `.selection` and resolves it when it runs.
enum FindingTarget: Hashable {
    case selection
    case finding(Finding.ID)
    case findings(Set<Finding.ID>)
}
