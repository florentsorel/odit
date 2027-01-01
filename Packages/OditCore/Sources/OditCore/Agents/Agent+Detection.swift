extension Agent {
    public static func detected(by finder: ExecutableFinder) -> [Agent] {
        AgentProfile.all.map { Agent(id: $0.id, isInstalled: finder.path(of: $0.command) != nil) }
    }

    public static func preferredID(in agents: [Agent], current: Agent.ID?) -> Agent.ID? {
        let installed = agents.filter(\.isInstalled).map(\.id)
        return installed.first { $0 == current } ?? installed.first
    }
}
