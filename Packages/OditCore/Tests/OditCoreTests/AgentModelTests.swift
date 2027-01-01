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

    @Test func claudeCodeGivesTheVersionsBehindItsNames() async throws {
        let answer = """
            {"type":"system","subtype":"other"}
            {"type":"control_response","response":{"subtype":"success","response":{"account":{},"models":[
            {"value":"default","resolvedModel":"claude-opus-5-5","displayName":"Default (recommended)"},
            {"value":"opus","resolvedModel":"claude-opus-5-5","displayName":"Opus 5.5","supportedEffortLevels":["low","max"]},
            {"value":"haiku","resolvedModel":"claude-haiku-5-5","displayName":"Haiku 5.5"},
            {"value":"claude-opus-5","resolvedModel":"claude-opus-5","displayName":"Opus 5"},
            {"value":"claude-opus-4-10","resolvedModel":"claude-opus-4-10","displayName":"Opus 4.10"},
            {"value":"claude-opus-4-9","resolvedModel":"claude-opus-4-9","displayName":"Opus 4.9"}]}}}
            """.replacing(",\n", with: ",").replacing("[\n", with: "[")
        let models = await claudeCodeModels(answer)
        #expect(models == [
            AgentModel(id: "opus", name: "Opus", currentVersion: "5.5", efforts: [.low, .maximum]),
            AgentModel(id: "haiku", name: "Haiku", currentVersion: "5.5"),
            AgentModel(id: "claude-haiku-5-5", name: "Haiku 5.5"),
            AgentModel(id: "claude-opus-5-5", name: "Opus 5.5", efforts: [.low, .maximum]),
            AgentModel(id: "claude-opus-5", name: "Opus 5"),
            AgentModel(id: "claude-opus-4-10", name: "Opus 4.10"),
            AgentModel(id: "claude-opus-4-9", name: "Opus 4.9"),
        ])
        #expect(models.map(\.fullName).prefix(3) == ["Opus 5.5", "Haiku 5.5", "Haiku 5.5"])
    }

    @Test(arguments: ["", "not json", #"{"type":"control_response","response":{"subtype":"error","error":"no"}}"#])
    func anOlderClaudeCodeKeepsItsNames(answer: String) async {
        #expect(await claudeCodeModels(answer).map(\.id) == ["fable", "opus", "sonnet", "haiku"])
    }

    @Test(arguments: ["Codex", "Antigravity"])
    func anAgentThatDoesNotAnswerHasNoModel(id: Agent.ID) async {
        #expect(await models(of: id, outputs: [:]).isEmpty)
    }

    private func claudeCodeModels(_ answer: String) async -> [AgentModel] {
        let arguments = "--print --input-format stream-json --output-format stream-json --verbose"
            + " --restricted --safe-mode --strict-mcp-config --no-session-persistence"
        return await models(of: "Claude Code", outputs: ["/a/claude \(arguments)": answer])
    }

    private func models(of id: Agent.ID, outputs: [String: String]) async -> [AgentModel] {
        guard let profile = AgentProfile.profile(of: id) else { return [] }
        return await AgentModelLoader(finder: finder, runner: StubCommandRunner(outputs: outputs)).models(of: profile)
    }
}
