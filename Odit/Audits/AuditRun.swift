import Foundation
import OditCore

struct AuditRun: Equatable {
    let repository: Repository
    let start: Date
    let isAutomatic: Bool
    var progress = AuditProgress()
}
