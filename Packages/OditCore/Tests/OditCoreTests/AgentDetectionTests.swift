import OditCore
import Testing

struct AgentDetectionTests {
    @Test func onlyTheCommandsFoundAreInstalled() {
        let agents = Agent.detected(by: finder("/b/claude", "/a/agy"))
        #expect(agents.filter(\.isInstalled).map(\.id) == ["Claude Code", "Antigravity"])
        #expect(agents.contains(Agent(id: "Codex", isInstalled: false)))
    }

    @Test func theFirstFolderWins() {
        #expect(finder("/a/gh", "/b/gh").path(of: "gh") == "/a/gh")
        #expect(finder("/c/gh").path(of: "gh") == nil)
    }

    @Test(arguments: [
        ("Codex", "Codex"),
        ("Gemini CLI", "Claude Code"),
        (nil, "Claude Code"),
    ] as [(Agent.ID?, Agent.ID)])
    func anInstalledChoiceIsKept(current: Agent.ID?, expected: Agent.ID) {
        let agents = Agent.detected(by: finder("/a/claude", "/a/codex"))
        #expect(Agent.preferredID(in: agents, current: current) == expected)
    }

    @Test func nothingIsPreferredWithoutAgent() {
        #expect(Agent.preferredID(in: Agent.detected(by: finder()), current: "Codex") == nil)
    }

    private func finder(_ paths: String...) -> ExecutableFinder {
        ExecutableFinder(folders: ["/a", "/b"]) { paths.contains($0) }
    }
}
