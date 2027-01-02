import OditCore
import SwiftUI

struct ReviewChanges: View {
    private static let defaultTitle = "Answer the review"

    @Environment(AppModel.self) private var model
    let finding: Finding
    let changes: [FileDiff]
    @State private var title: String
    @State private var isDiscarding = false

    init(finding: Finding, changes: [FileDiff]) {
        self.finding = finding
        self.changes = changes
        _title = State(initialValue: finding.localFix?.reviewFix?.title ?? Self.defaultTitle)
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Spacing.section) {
                if let error = model.reviewErrors[finding.id] {
                    ReviewErrorView(error: error)
                }
                summary
                commitTitle
                ForEach(changes) { file in
                    FileDiffView(file: file)
                }
            }
            .padding(Spacing.section)
        }
        .disabled(isBusy)
        .toolbar {
            ToolbarItem {
                ToolbarTextButton(title: "Discard Changes…", role: .destructive) { isDiscarding = true }
                    .disabled(isBusy)
            }
            ToolbarSpacer(.fixed)
            ToolbarItem {
                ToolbarTextButton(title: isBusy ? "Pushing…" : "Push to Pull Request", action: push)
                    .buttonStyle(.borderedProminent)
                    .disabled(isBusy || trimmedTitle.isEmpty || !model.isGitHubCommandLineInstalled)
            }
        }
        .alert("Discard These Changes?", isPresented: $isDiscarding) {
            Button("Discard Changes", role: .destructive) { model.discardReviewFix(of: finding) }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The pull request stays as it is on GitHub. What was changed since the last push is deleted from this Mac.")
        }
    }

    @ViewBuilder private var summary: some View {
        if let fix = finding.localFix?.reviewFix {
            VStack(alignment: .leading, spacing: Spacing.related) {
                Text("What Changed")
                    .font(.headline)
                MarkdownText(markdown: fix.summary)
                Text(verbatim: "\(finding.id) · \(fix.model ?? fix.agentID)")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        } else if finding.localFix?.hasUnfinishedAnswer == true {
            Label {
                Text("The agent was interrupted while it answered the review. Its changes may be incomplete: check them, or discard them to start again.")
            } icon: {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
            }
        } else {
            Label("These changes are not in the pull request yet.", systemImage: "info.circle")
        }
    }

    private var commitTitle: some View {
        VStack(alignment: .leading, spacing: Spacing.tight) {
            TextField("Commit title", text: $title)
                .textFieldStyle(.roundedBorder)
            if let coAuthor = model.reviewCoAuthor(of: finding) {
                Text("Co-author of the commit: \(coAuthor.name)")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var isBusy: Bool {
        model.busyFindingIDs.contains(finding.id)
    }

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func push() {
        model.pushReviewFix(of: finding, title: trimmedTitle)
    }
}
