import Foundation

public protocol GitHubCommandLine: Sendable {
    func token() async throws -> String
}
