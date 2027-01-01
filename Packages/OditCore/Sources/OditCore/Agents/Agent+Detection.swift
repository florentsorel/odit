extension Agent {
    private static let commands: KeyValuePairs = [
        "Claude Code": "claude",
        "Codex": "codex",
        "Gemini CLI": "gemini",
        "Antigravity": "agy",
        "Cursor Agent": "cursor-agent",
    ]

    public static func detected(by finder: ExecutableFinder) -> [Agent] {
        commands.map { Agent(id: $0.key, isInstalled: finder.path(of: $0.value) != nil) }
    }

    public static func preferredID(in agents: [Agent], current: Agent.ID?) -> Agent.ID? {
        let installed = agents.filter(\.isInstalled).map(\.id)
        return installed.first { $0 == current } ?? installed.first
    }
}
