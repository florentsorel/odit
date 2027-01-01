import OditCore
import Testing

struct OnboardingStepTests {
    private let agents = [Agent(id: "Claude Code", isInstalled: true)]

    @Test func stepsFollowEachOtherWithoutGap() {
        var visited: [OnboardingStep] = []
        var step: OnboardingStep? = .welcome
        while let current = step {
            visited.append(current)
            step = current.next
        }
        #expect(visited == OnboardingStep.allCases)
        #expect(OnboardingStep.welcome.previous == nil)
        #expect(OnboardingStep.schedule.previous == .repositories)
        #expect(visited.map(\.number) == Array(1...OnboardingStep.allCases.count))
    }

    @Test func gitHubStepWaitsForTheSignIn() {
        let workspace = Fixtures.workspace()
        for signIn in [GitHubSignIn.signedOut, .connecting, .showingCode(Fixtures.deviceCode), .waitingForApproval(Fixtures.deviceCode)] {
            #expect(!OnboardingStep.gitHub.canContinue(workspace: workspace, gitHubSignIn: signIn, agents: agents))
        }
        #expect(OnboardingStep.gitHub.canContinue(workspace: workspace, gitHubSignIn: .signedIn(login: "octocat", method: .token), agents: agents))
    }

    @Test func agentStepNeedsAnInstalledAgent() {
        let missing = [Agent(id: "Codex", isInstalled: false)]
        let workspace = Fixtures.workspace()
        #expect(!OnboardingStep.agent.canContinue(workspace: workspace, gitHubSignIn: .signedOut, agents: missing))
        #expect(OnboardingStep.agent.canContinue(workspace: workspace, gitHubSignIn: .signedOut, agents: agents))
    }

    @Test func organizationsStepNeedsOneOrganization() {
        var workspace = Fixtures.workspace()
        #expect(OnboardingStep.organizations.canContinue(workspace: workspace, gitHubSignIn: .signedOut, agents: agents))
        workspace.organizations[0].isSelected = false
        #expect(!OnboardingStep.organizations.canContinue(workspace: workspace, gitHubSignIn: .signedOut, agents: agents))
    }

    @Test func repositoriesStepNeedsOneAuditedRepository() {
        var workspace = Fixtures.workspace()
        #expect(OnboardingStep.repositories.canContinue(workspace: workspace, gitHubSignIn: .signedOut, agents: agents))
        workspace.setIncluded(false, for: ["acme/payments"])
        #expect(!OnboardingStep.repositories.canContinue(workspace: workspace, gitHubSignIn: .signedOut, agents: agents))
    }
}
