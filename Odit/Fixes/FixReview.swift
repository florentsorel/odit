import AppKit
import OditCore
import SwiftUI

struct FixReview: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let finding: Finding
    let fix: LocalFix
    @State private var files: [FileDiff]?
    @State private var hasFailed = false
    /// An alert of its own: the one of the main window would open there.
    @State private var pendingDiscard: Finding?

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
            }
            ToolbarItem {
                ToolbarTextButton(title: "Mark as Fixed", action: markAsFixed)
            }
        }
        .discardFixAlert(for: $pendingDiscard)
        .task(id: fix, loadChanges)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            Task { await loadChanges() }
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

    private func markAsFixed() {
        model.apply(.markAsFixed, toFinding: finding.id)
        dismiss()
    }
}
