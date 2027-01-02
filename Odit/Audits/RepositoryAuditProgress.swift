import OditCore
import SwiftUI

struct RepositoryAuditProgress: View {
    @Environment(AppModel.self) private var model
    let repositoryID: Repository.ID

    var body: some View {
        if let run = model.currentAudit, run.repository.id == repositoryID {
            AuditProgressCard(progress: run.progress) {
                AuditSteps(progress: run.progress)
            } status: {
                CurrentActivityLabel(progress: run.progress)
            } trailing: {
                Text(run.start, style: .timer)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        } else if let audit = model.finishedAudits[repositoryID] {
            AuditProgressCard(progress: audit.run.progress) {
                FinishedAuditLabel(audit: audit)
            } status: {
                Text("What the agent did")
            } trailing: {
                Button("Close", action: close)
            }
        }
    }

    private func close() {
        model.finishedAudits[repositoryID] = nil
    }
}
