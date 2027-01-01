import OditCore
import SwiftUI

struct PullRequestSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let finding: Finding
    @State private var draft: PullRequestDraft
    @State private var isCreating = false
    @State private var error: AuditError?

    init(finding: Finding) {
        self.finding = finding
        _draft = State(initialValue: finding.localFix.map { PullRequestDraft(finding: finding, fix: $0) }
            ?? PullRequestDraft(title: finding.title, body: ""))
    }

    var body: some View {
        Form {
            Section {
                PullRequestField("Title") {
                    TextField("Title", text: $draft.title)
                        .textFieldStyle(.plain)
                        .labelsHidden()
                }
                PullRequestField("Description") {
                    TextEditor(text: $draft.body)
                        .font(.body)
                        .scrollContentBackground(.hidden)
                        .padding(.horizontal, -Layout.textEditorInset)
                        .frame(height: Layout.pullRequestBodyHeight)
                        .accessibilityLabel("Description")
                }
            } header: {
                Text("Create a Pull Request")
                    .font(.headline)
            } footer: {
                PullRequestNotice(finding: finding, isCreating: isCreating, error: error)
            }
        }
        .formStyle(.grouped)
        .disabled(isCreating)
        .frame(width: Layout.pullRequestWidth)
        .fixedSize(horizontal: false, vertical: true)
        .interactiveDismissDisabled(isCreating)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", action: close)
                    .disabled(isCreating)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Create", action: create)
                    .disabled(!canCreate)
            }
        }
    }

    /// The sheet can be open on the main window and on the review of the fix at the same time.
    private var canCreate: Bool {
        draft.isComplete && model.isGitHubCommandLineInstalled && !model.busyFindingIDs.contains(finding.id)
            && model.workspace.finding(id: finding.id)?.status == .fixReady
    }

    private func create() {
        isCreating = true
        error = nil
        Task {
            do throws(AuditError) {
                try await model.createPullRequest(draft, for: finding)
                dismiss()
            } catch {
                self.error = error
            }
            isCreating = false
        }
    }

    private func close() {
        dismiss()
    }
}
