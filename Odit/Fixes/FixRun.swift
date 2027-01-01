import Foundation
import OditCore

struct FixRun: Equatable {
    let finding: Finding
    let start: Date
    var progress = AuditProgress()
}
