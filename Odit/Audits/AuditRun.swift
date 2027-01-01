import Foundation
import OditCore

struct AuditRun: Equatable {
    let repository: Repository
    let start: Date
    var progress = AuditProgress()
}
