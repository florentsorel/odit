import Foundation
import OditCore

extension OnboardingStep {
    var continueTitle: LocalizedStringResource {
        switch self {
        case .welcome: "Get Started"
        case .schedule: "Start Auditing"
        default: "Continue"
        }
    }
}
