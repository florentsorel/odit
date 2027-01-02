import AppKit
import OditCore
import SwiftUI

struct ReviewsWindow: View {
    @Environment(AppModel.self) private var model
    let findingID: Finding.ID?
    @State private var changes: [FileDiff]?
    @State private var failure: AuditError?

    var body: some View {
        if let findingID, let finding = model.workspace.finding(id: findingID), finding.localFix?.pullRequest != nil {
            content(for: finding)
                .followsFront(as: .reviews(finding.id))
                .navigationTitle(Text(verbatim: finding.title))
                .navigationSubtitle(Text(verbatim: subtitle(for: finding)))
                .toolbar {
                    ToolbarItem { OpenFolderMenu(folder: model.fixFolders.worktree(of: finding)) }
                    ToolbarSpacer(.fixed)
                }
                .onChange(of: isBusy(finding)) { changes = nil }
                .task(id: isBusy(finding)) { await reload(finding) }
                .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
                    Task { await reload(finding) }
                }
        } else {
            ContentUnavailableView("This pull request is no longer open.", systemImage: "arrow.triangle.pull")
        }
    }

    @ViewBuilder private func content(for finding: Finding) -> some View {
        if let run = model.currentFix, run.finding.id == finding.id {
            ReviewProgressView(run: run)
        } else if let failure {
            ScrollView {
                UnreadableChangesView(error: failure)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Spacing.section)
            }
        } else if let changes, !changes.isEmpty {
            ReviewChanges(finding: finding, changes: changes)
        } else if changes != nil {
            ReviewThreadList(finding: finding)
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func subtitle(for finding: Finding) -> String {
        let number = finding.pullRequestNumber.map { " #\($0)" } ?? ""
        return "\(finding.repositoryID)\(number)"
    }

    private func isBusy(_ finding: Finding) -> Bool {
        model.busyFindingIDs.contains(finding.id)
    }

    /// The worktree is left alone while the agent or git works in it.
    private func reload(_ finding: Finding) async {
        guard !isBusy(finding) else { return }
        do throws(AuditError) {
            changes = try await model.unsentChanges(of: finding)
            failure = nil
        } catch {
            guard !Task.isCancelled else { return }
            failure = error
        }
        await model.loadReviews(of: finding.id)
    }
}
