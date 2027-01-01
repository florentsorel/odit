import Foundation
import OditCore

extension Repository {
    var subtitle: LocalizedStringResource {
        if let lastAudit {
            "\(organizationID), audited \(lastAudit.formatted(.relative(presentation: .named)))"
        } else {
            "\(organizationID), never audited"
        }
    }
}
