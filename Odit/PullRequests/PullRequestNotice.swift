import OditCore
import SwiftUI

struct PullRequestNotice: View {
    @Environment(AppModel.self) private var model
    let finding: Finding
    let isCreating: Bool
    let error: AuditError?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.related) {
            if model.isGitHubCommandLineInstalled {
                Text("The changes are sent to \(finding.repositoryID) with the account of the GitHub CLI. Everyone who can see this repository can read them.")
            } else {
                Text("Opening a pull request also needs the GitHub CLI, which is not installed on this Mac.")
            }
            if let coAuthor = model.coAuthor(of: finding) {
                Text("Co-author of the commit: \(coAuthor.name)")
            }
            if isCreating {
                HStack(spacing: Spacing.related) {
                    ProgressView()
                        .controlSize(.small)
                        .accessibilityHidden(true)
                    Text("Creating the pull request…")
                }
            }
            if let error {
                Label {
                    VStack(alignment: .leading, spacing: Spacing.tight) {
                        Text(error.message)
                        if let details = error.details {
                            Text(verbatim: details)
                                .foregroundStyle(.secondary)
                                .textSelection(.enabled)
                        }
                    }
                } icon: {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}
