public struct AgentModelLoader: Sendable {
    private let finder: ExecutableFinder
    private let runner: any CommandRunner

    public init(finder: ExecutableFinder, runner: any CommandRunner) {
        self.finder = finder
        self.runner = runner
    }

    public func models(of profile: AgentProfile) async -> [AgentModel] {
        switch profile.models {
        case .known(let models):
            return models
        case .listed(let arguments, let read):
            guard let path = finder.path(of: profile.command) else { return [] }
            let output = try? await runner.output(of: path, arguments: arguments)
            return output.map(read) ?? []
        }
    }
}
