import Foundation
import OditCore

struct FinishedAudit: Equatable {
    let run: AuditRun
    let end: Date
    let findingCount: Int

    var duration: Duration {
        .seconds(end.timeIntervalSince(run.start))
    }
}
