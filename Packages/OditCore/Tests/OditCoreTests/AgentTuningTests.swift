import Foundation
import OditCore
import Testing

struct AgentTuningTests {
    private let settings = AgentTuning(model: "opus", effort: .high)

    @Test func aRepositoryOnlyReplacesWhatItChooses() {
        #expect(AgentTuning().completed(by: settings) == settings)
        #expect(AgentTuning(model: "haiku").completed(by: settings) == AgentTuning(model: "haiku", effort: .high))
        #expect(AgentTuning(effort: .low).completed(by: settings) == AgentTuning(model: "opus", effort: .low))
    }

    @Test func anEffortTheModelDoesNotHaveIsDropped() {
        #expect(settings.keepingEffort(among: [.low, .medium]) == AgentTuning(model: "opus"))
        #expect(settings.keepingEffort(among: [.high]) == settings)
    }

    @Test(arguments: [
        ("Claude Code", ["--model", "m", "--effort", "high"]),
        ("Codex", ["--model", "m", "--config", #"model_reasoning_effort="high""#]),
        ("Gemini CLI", ["--model", "m"]),
        ("Antigravity", ["--model", "m", "--effort", "high"]),
    ])
    func eachAgentHasItsOwnArguments(id: Agent.ID, expected: [String]) throws {
        let profile = try #require(AgentProfile.profile(of: id))
        #expect(profile.arguments(for: AgentTuning(model: "m", effort: .high)) == expected)
        #expect(profile.arguments(for: AgentTuning()).isEmpty)
    }

    @Test func effortsFollowTheModel() throws {
        let profile = try #require(AgentProfile.profile(of: "Antigravity"))
        let models = [AgentModel(id: "small", name: "Small", efforts: [.low])]
        #expect(profile.efforts(forModel: "small", in: models) == [.low])
        #expect(profile.efforts(forModel: "typed-by-hand", in: models) == [.low, .medium, .high])
    }

    @Test func anInheritedEffortIsDroppedWhenTheModelDoesNotHaveIt() throws {
        let profile = try #require(AgentProfile.profile(of: "Codex"))
        let models = [
            AgentModel(id: "opus", name: "Opus", efforts: [.low, .high]),
            AgentModel(id: "small", name: "Small", efforts: [.low]),
        ]
        #expect(profile.tuning(AgentTuning(), inheriting: settings, models: models) == settings)
        #expect(
            profile.tuning(AgentTuning(model: "small"), inheriting: settings, models: models)
                == AgentTuning(model: "small")
        )
    }

    @Test func aRepositoryKeepsOneTuningPerAgent() throws {
        var repository = Repository(organizationID: "acme", name: "payments")
        repository.setTuning(AgentTuning(model: "haiku"), of: "Claude Code")
        let saved = try JSONDecoder().decode(Repository.self, from: JSONEncoder().encode(repository))
        #expect(saved.tuning(of: "Claude Code").model == "haiku")
        #expect(saved.tuning(of: "Codex").isEmpty)
        repository.setTuning(AgentTuning(), of: "Claude Code")
        #expect(repository == Repository(organizationID: "acme", name: "payments"))
    }

    @Test func aFindingHasItsOwnTuning() {
        var workspace = Fixtures.workspace(findings: [Fixtures.finding("AUD-0001"), Fixtures.finding("AUD-0002")])
        workspace.setTuning(settings, of: "Claude Code", forFinding: "AUD-0001")
        #expect(workspace.finding(id: "AUD-0001")?.tuning(of: "Claude Code") == settings)
        #expect(workspace.finding(id: "AUD-0001")?.tuning(of: "Codex").isEmpty == true)
        #expect(workspace.finding(id: "AUD-0002")?.tuning(of: "Claude Code").isEmpty == true)
    }

    @Test func choicesSavedBeforeTuningsStillLoad() throws {
        let saved = #"{"id":"acme/a","organizationID":"acme","name":"a","isIncluded":true,"mode":"manual","isPriority":false}"#
        #expect(try JSONDecoder().decode(Repository.self, from: Data(saved.utf8)).mode == .manual)
    }
}
