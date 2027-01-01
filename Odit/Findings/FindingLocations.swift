import OditCore
import SwiftUI

struct FindingLocations: View {
    let finding: Finding

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.related) {
            Text("In the code")
                .font(.headline)
            ForEach(finding.locations, id: \.self) { location in
                if let commit = finding.commit, let page = location.page(in: finding.repositoryID, at: commit) {
                    Link(destination: page) {
                        Text(verbatim: "\(location.path):\(location.line)")
                            .multilineTextAlignment(.leading)
                    }
                    .help("Open this line on GitHub")
                }
            }
        }
    }
}
