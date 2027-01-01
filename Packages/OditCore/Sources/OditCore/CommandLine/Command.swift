import Foundation

public struct Command: Equatable, Sendable {
    public let path: String
    public let arguments: [String]
    public let environment: [String: String]
    public let folder: URL?
    public let input: String

    public init(
        path: String,
        arguments: [String],
        environment: [String: String] = [:],
        folder: URL? = nil,
        input: String = ""
    ) {
        self.path = path
        self.arguments = arguments
        self.environment = environment
        self.folder = folder
        self.input = input
    }
}
