public struct AgentModelLoader: Sendable {
    private let finder: ExecutableFinder
    private let runner: any CommandRunner

    public init(finder: ExecutableFinder, runner: any CommandRunner) {
        self.finder = finder
        self.runner = runner
    }

    @concurrent
    public func models(of profile: AgentProfile) async -> [AgentModel] {
        switch profile.models {
        case .known(let models):
            return models
        case .listed(let arguments, let input, let read, let knownModels):
            guard let path = finder.path(of: profile.command) else { return knownModels }
            let result = try? await runner.run(Command(path: path, arguments: arguments, input: input))
            let models = result.map { $0.hasSucceeded ? read($0.output) : [] } ?? []
            return models.isEmpty ? knownModels : models
        }
    }
}
