import OditCore
import SwiftUI

struct ReviewThreadList: View {
    @Environment(AppModel.self) private var model
    let finding: Finding
    @State private var selection: Set<ReviewThread.ID> = []

    var body: some View {
        @Bindable var model = model
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Spacing.section) {
                if let error = model.reviewErrors[finding.id] {
                    ReviewErrorView(error: error)
                }
                ForEach(threads) { thread in
                    ReviewThreadRow(thread: thread, isSelected: isSelected(thread))
                }
            }
            .padding(Spacing.section)
        }
        .overlay {
            if threads.isEmpty {
                ContentUnavailableView(
                    "No Comments to Answer",
                    systemImage: "checkmark.bubble",
                    description: Text("The comments that are not resolved on GitHub are shown here.")
                )
            }
        }
        .toolbar {
            ToolbarItem {
                ToolbarTextButton(title: isEverythingSelected ? "Deselect All" : "Select All", action: toggleAll)
                    .disabled(threads.isEmpty)
            }
            ToolbarSpacer(.fixed)
            ToolbarItem {
                AgentTuningMenu(
                    tuning: $model[fixTuningOf: finding.id],
                    inherited: model.inheritedFixTuning(of: finding),
                    isInToolbar: true
                )
            }
            ToolbarSpacer(.fixed)
            ToolbarItem {
                ToolbarTextButton(title: fixTitle, action: fix)
                    .buttonStyle(.borderedProminent)
                    .disabled(selectedThreads.isEmpty || !model.canStartFix)
            }
        }
    }

    private var threads: [ReviewThread] {
        model.unansweredThreads(of: finding)
    }

    private var selectedThreads: [ReviewThread] {
        threads.filter { selection.contains($0.id) }
    }

    private var isEverythingSelected: Bool {
        !threads.isEmpty && selectedThreads.count == threads.count
    }

    private var fixTitle: LocalizedStringResource {
        selectedThreads.isEmpty ? "Fix Comments" : "Fix \(selectedThreads.count) Comments"
    }

    private func isSelected(_ thread: ReviewThread) -> Binding<Bool> {
        Binding {
            selection.contains(thread.id)
        } set: { isSelected in
            if isSelected {
                selection.insert(thread.id)
            } else {
                selection.remove(thread.id)
            }
        }
    }

    private func toggleAll() {
        selection = isEverythingSelected ? [] : Set(threads.map(\.id))
    }

    private func fix() {
        model.startReviewFix(of: finding, for: selectedThreads)
    }
}
