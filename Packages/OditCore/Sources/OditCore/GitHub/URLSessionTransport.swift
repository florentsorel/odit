import Foundation

public struct URLSessionTransport: HTTPTransport {
    private let session = URLSession(configuration: Self.configuration)

    /// GitHub lets its answers be reused for a minute, which would hide a merge for as long.
    static var configuration: URLSessionConfiguration {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.urlCache = nil
        return configuration
    }

    public init() {}

    public func send(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response) = try await session.data(for: request)
        guard let response = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        return (data, response)
    }
}
