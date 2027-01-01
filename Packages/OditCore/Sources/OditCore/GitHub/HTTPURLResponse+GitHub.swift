import Foundation

extension HTTPURLResponse {
    var nextPageURL: URL? {
        let links = value(forHTTPHeaderField: "Link")?.split(separator: ",") ?? []
        return links
            .first { $0.contains("rel=\"next\"") }
            .flatMap { $0.firstMatch(of: /<([^>]+)>/) }
            .flatMap { URL(string: String($0.1)) }
    }

    /// GitHub also refuses too many requests in a short time. The account then has requests left, and the answer says
    /// how long to wait.
    var isRateLimited: Bool {
        statusCode == 429 || hasNoRequestLeft || secondsToWait != nil
    }

    func rateLimitEnd(from date: Date) -> Date? {
        if let secondsToWait { return date.addingTimeInterval(secondsToWait) }
        guard hasNoRequestLeft else { return nil }
        return value(forHTTPHeaderField: "X-RateLimit-Reset").flatMap(TimeInterval.init).map(Date.init(timeIntervalSince1970:))
    }

    private var hasNoRequestLeft: Bool {
        value(forHTTPHeaderField: "X-RateLimit-Remaining") == "0"
    }

    private var secondsToWait: TimeInterval? {
        value(forHTTPHeaderField: "Retry-After").flatMap(TimeInterval.init)
    }
}
