import OditCore
import SwiftUI

struct OnboardingStepContent: View {
    let step: OnboardingStep

    var body: some View {
        switch step {
        case .welcome: WelcomeStep()
        case .gitHub: GitHubStep()
        case .agent: AgentStep()
        case .organizations: OrganizationsStep()
        case .repositories: RepositoriesStep()
        case .schedule: ScheduleStep()
        }
    }
}
