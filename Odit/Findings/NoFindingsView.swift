import OditCore
import SwiftUI

struct NoFindingsView: View {
    enum Reason {
        case search
        case scope(FindingScope)
    }

    let reason: Reason

    var body: some View {
        switch reason {
        case .search:
            ContentUnavailableView.search
        case .scope(.open), .scope(.all):
            ContentUnavailableView(
                "No Findings",
                systemImage: "checkmark.seal",
                description: Text("Odit adds findings here after each audit.")
            )
        case .scope(.closed):
            nothingClosed("No Closed Findings")
        case .scope(.fixed):
            nothingClosed("No Fixed Findings")
        case .scope(.rejected):
            nothingClosed("No Rejected Findings")
        }
    }

    private func nothingClosed(_ title: LocalizedStringKey) -> some View {
        ContentUnavailableView(
            title,
            systemImage: "checkmark.circle",
            description: Text("The findings that are fixed or rejected are kept here.")
        )
    }
}
