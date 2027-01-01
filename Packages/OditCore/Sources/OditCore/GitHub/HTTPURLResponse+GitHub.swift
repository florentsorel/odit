import Foundation

extension HTTPURLResponse {
    var nextPageURL: URL? {
        let links = value(forHTTPHeaderField: "Link")?.split(separator: ",") ?? []
        return links
            .first { $0.contains("rel=\"next\"") }
            .flatMap { $0.firstMatch(of: /<([^>]+)>/) }
            .flatMap { URL(string: String($0.1)) }
    }

    var hasNoRequestLeft: Bool {
        statusCode == 429 || value(forHTTPHeaderField: "X-RateLimit-Remaining") == "0"
    }
}
