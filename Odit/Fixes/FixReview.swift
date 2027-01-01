import AppKit
import OditCore
import SwiftUI

struct FixReview: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    let finding: Finding
    let fix: LocalFix
    @State private var files: [FileDiff]?
    @State private var hasFailed = false
    /// An alert of its own: the one of the main window would open there.
    @State private var pendingDiscard: Finding?
    @State private var pendingPullRequest: Finding?

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Spacing.section) {
                FixSummary(finding: finding, fix: fix)
                changes
            }
            .padding(Spacing.section)
        }
        .navigationTitle(Text(verbatim: finding.title))
        .navigationSubtitle(Text(verbatim: "\(finding.repositoryID) · \(fix.branch)"))
        .toolbar {
            ToolbarItem { OpenFolderMenu(folder: model.fixFolders.worktree(of: finding)) }
            ToolbarSpacer(.fixed)
            ToolbarItem {
                ToolbarTextButton(title: "Discard Fix…", role: .destructive, action: requestDiscard)
                    .disabled(model.busyFindingIDs.contains(finding.id))
            }
            ToolbarSpacer(.fixed)
            ToolbarItem { pullRequestButton }
        }
        .discardFixAlert(for: $pendingDiscard)
        .sheet(item: $pendingPullRequest, content: PullRequestSheet.init)
        .task(id: fix, loadChanges)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            Task { await loadChanges() }
        }
    }

    @ViewBuilder private var pullRequestButton: some View {
        if let url = fix.pullRequest {
            ToolbarTextButton(title: "Open Pull Request") { openURL(url) }
        } else {
            ToolbarTextButton(title: "Create Pull Request…", action: requestPullRequest)
                .buttonStyle(.borderedProminent)
                .disabled(model.busyFindingIDs.contains(finding.id))
        }
    }

    @ViewBuilder private var changes: some View {
        if hasFailed {
            Label("The changes of this fix cannot be read.", systemImage: "exclamationmark.triangle")
        } else if let files {
            ForEach(files) { file in
                FileDiffView(file: file)
            }
        } else {
            ProgressView()
                .frame(maxWidth: .infinity)
        }
    }

    private func loadChanges() async {
        do {
            files = try await model.changes(of: finding)
            hasFailed = false
        } catch {
            hasFailed = !Task.isCancelled
        }
    }

    private func requestDiscard() {
        pendingDiscard = finding
    }

    private func requestPullRequest() {
        pendingPullRequest = finding
    }
}
