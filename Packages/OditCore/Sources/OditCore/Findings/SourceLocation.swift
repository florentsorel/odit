import Foundation

public struct SourceLocation: Codable, Hashable, Sendable {
    public let path: String
    public let line: Int

    public init(path: String, line: Int) {
        self.path = path
        self.line = line
    }

    public func page(in repositoryID: Repository.ID, at commit: String) -> URL? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "github.com"
        components.path = "/\(repositoryID)/blob/\(commit)/\(path)"
        components.fragment = "L\(line)"
        return components.url
    }
}
