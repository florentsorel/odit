import Foundation
import OditCore

actor StubTransport: HTTPTransport {
    enum Reply {
        case json(String, status: Int = 200, headers: [String: String] = [:])
        case failure(URLError.Code)
    }

    private var replies: [String: [Reply]]
    private(set) var requests: [URLRequest] = []

    init(_ replies: [String: [Reply]]) {
        self.replies = replies
    }

    func send(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        requests.append(request)
        let url = request.url!
        guard var queue = replies[url.path()], !queue.isEmpty else { throw URLError(.unsupportedURL) }
        let reply = queue.removeFirst()
        replies[url.path()] = queue
        switch reply {
        case .failure(let code):
            throw URLError(code)
        case .json(let body, let status, let headers):
            let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: headers)!
            return (Data(body.utf8), response)
        }
    }

    func bodies(at path: String) -> [String] {
        requests.filter { $0.url?.path() == path }.map { String(decoding: $0.httpBody ?? Data(), as: UTF8.self) }
    }

    func authorizations(at path: String) -> [String?] {
        requests.filter { $0.url?.path() == path }.map { $0.value(forHTTPHeaderField: "Authorization") }
    }
}
