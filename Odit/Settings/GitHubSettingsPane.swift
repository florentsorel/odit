import SwiftUI

struct GitHubSettingsPane: View {
    var body: some View {
        VStack(alignment: .leading) {
            GitHubConnectionView()
            Text("If Odit can no longer reach your organizations or repositories, sign out and sign in again. Your choices and your findings are kept.")
                .foregroundStyle(.secondary)
                .padding(.top)
        }
        .fixedSize(horizontal: false, vertical: true)
        .scenePadding()
    }
}
