import Foundation
import OditCore

extension Agent {
    var detail: LocalizedStringResource {
        if !isInstalled {
            "Not installed on this Mac"
        } else if AgentProfile.profile(of: id)?.canAudit == true {
            "Found on this Mac"
        } else {
            "Found on this Mac. It cannot audit yet."
        }
    }
}
