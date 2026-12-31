import Foundation
import OditCore

extension Agent {
    var detail: LocalizedStringResource {
        isInstalled ? "Found on this Mac" : "Not installed on this Mac"
    }
}
