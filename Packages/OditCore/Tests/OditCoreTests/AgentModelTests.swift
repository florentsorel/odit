@testable import OditCore
import Testing

struct AgentModelTests {
    private let finder = ExecutableFinder(folders: ["/a"]) { _ in true }

    @Test func antigravityGroupsTheEffortsOfAModel() async throws {
        let list = """
            gemini-pro-high\tGemini Pro (High)
            gemini-pro-xhigh\tGemini Pro (XHigh)
            gemini-pro-low\tGemini Pro (Low)
            orchestrator\tOrchestrator
            not a model
            """
        #expect(await models(of: "Antigravity", outputs: ["/a/agy models": list]) == [
            AgentModel(id: "gemini-pro", name: "Gemini Pro", efforts: [.low, .high, .veryHigh]),
            AgentModel(id: "orchestrator", name: "Orchestrator"),
        ])
    }

    @Test func codexHidesTheModelsItDoesNotList() async throws {
        let catalog = """
            {"models":[
            {"slug":"big","display_name":"Big","visibility":"list","supported_reasoning_levels":[{"effort":"low"},{"effort":"ultra"}]},
            {"slug":"internal","display_name":"Internal","visibility":"hide","supported_reasoning_levels":[]}]}
            """
        #expect(await models(of: "Codex", outputs: ["/a/codex debug models": catalog]) == [
            AgentModel(id: "big", name: "Big", efforts: [.low, AgentEffort(rawValue: "ultra")]),
        ])
    }

    @Test(arguments: ["Codex", "Antigravity"])
    func anAgentThatDoesNotAnswerHasNoModel(id: Agent.ID) async {
        #expect(await models(of: id, outputs: [:]).isEmpty)
    }

    private func models(of id: Agent.ID, outputs: [String: String]) async -> [AgentModel] {
        guard let profile = AgentProfile.profile(of: id) else { return [] }
        return await AgentModelLoader(finder: finder, runner: StubCommandRunner(outputs: outputs)).models(of: profile)
    }
}
