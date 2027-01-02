import Foundation

public struct Command: Equatable, Sendable {
    public let path: String
    public let arguments: [String]
    public let environment: [String: String]
    public let folder: URL?
    public let input: String
    /// Only git and `gh` get what the environment of the app has to access GitHub. An agent never does.
    public let usesGitHubAccount: Bool

    public init(
        path: String,
        arguments: [String],
        environment: [String: String] = [:],
        folder: URL? = nil,
        input: String = "",
        usesGitHubAccount: Bool = false
    ) {
        self.path = path
        self.arguments = arguments
        self.environment = environment
        self.folder = folder
        self.input = input
        self.usesGitHubAccount = usesGitHubAccount
    }

    func adding(_ variables: [String: String]) -> Command {
        Command(
            path: path,
            arguments: arguments,
            environment: environment.merging(variables) { $1 },
            folder: folder,
            input: input,
            usesGitHubAccount: usesGitHubAccount
        )
    }
}
