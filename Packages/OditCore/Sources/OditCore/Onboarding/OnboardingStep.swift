public enum OnboardingStep: Int, CaseIterable, Sendable {
    case welcome
    case gitHub
    case agent
    case organizations
    case repositories
    case schedule

    public var number: Int { rawValue + 1 }
    public var previous: OnboardingStep? { OnboardingStep(rawValue: rawValue - 1) }
    public var next: OnboardingStep? { OnboardingStep(rawValue: rawValue + 1) }

    public func canContinue(workspace: Workspace, gitHubSignIn: GitHubSignIn, agents: [Agent]) -> Bool {
        switch self {
        case .welcome, .schedule: true
        case .gitHub: gitHubSignIn.isSignedIn
        case .agent: agents.contains(where: \.isInstalled)
        case .organizations: !workspace.selectedOrganizations.isEmpty
        case .repositories: !workspace.auditedRepositories.isEmpty
        }
    }
}
