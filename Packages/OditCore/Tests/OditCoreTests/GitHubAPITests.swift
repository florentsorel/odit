import Foundation
@testable import OditCore
import Testing

struct GitHubAPITests {
    @Test func catalogFollowsEveryPageAndSkipsArchivedRepositories() async throws {
        let next = #"<https://api.github.com/user/repos?per_page=100&page=2>; rel="next", <https://api.github.com/x>; rel="last""#
        let transport = StubTransport([
            "/user/orgs": [.json(#"[{"login":"acme"},{"login":"empty"}]"#)],
            "/user/repos": [
                .json("[\(repository("acme", "tracker")),\(repository("acme", "old", archived: true))]", headers: ["Link": next]),
                .json("[\(repository("octocat", "dotfiles")),\(repository("acme", "payments"))]"),
            ],
        ])
        let catalog = try await GitHubAPI(transport: transport).catalog(token: "secret")
        #expect(catalog.organizationIDs == ["acme", "empty", "octocat"])
        #expect(catalog.repositories.map(\.name) == ["dotfiles", "payments", "tracker"])
        #expect(catalog.repositories.map(\.isPrivate) == [false, true, false])
        #expect(catalog.repositories.map(\.lastPush) == [nil, Date(timeIntervalSince1970: 1_750_000_000), nil])
        #expect(await transport.authorizations(at: "/user/repos") == ["Bearer secret", "Bearer secret"])
    }

    @Test(arguments: [
        (401, [:], GitHubError.unauthorized),
        (403, ["X-RateLimit-Remaining": "0"], .rateLimited(until: nil)),
        (403, ["X-RateLimit-Remaining": "0", "X-RateLimit-Reset": "1800000000"], .rateLimited(until: Date(timeIntervalSince1970: 1_800_000_000))),
        (403, ["X-RateLimit-Remaining": "12"], .unexpected),
        (429, [:], .rateLimited(until: nil)),
        (500, [:], .unexpected),
    ] as [(Int, [String: String], GitHubError)])
    func refusalsHaveACause(status: Int, headers: [String: String], expected: GitHubError) async {
        let transport = StubTransport(["/user": [.json("{}", status: status, headers: headers)]])
        await #expect(throws: expected) { try await GitHubAPI(transport: transport).login(token: "secret") }
    }

    @Test(arguments: [
        ("open", false, PullRequestState.open), ("closed", false, .closed), ("closed", true, .merged),
    ])
    func aPullRequestHasAState(state: String, merged: Bool, expected: PullRequestState) async throws {
        let answer = #"{"number":7,"state":"\#(state)","merged":\#(merged),"merged_at":\#(merged ? "\"2025-06-15T15:06:40Z\"" : "null"),"head":{"sha":"abc"}}"#
        let transport = StubTransport(["/repos/acme/payments/pulls/7": [.json(answer)]])
        let page = try #require(URL(string: "https://github.com/acme/payments/pull/7"))
        let pullRequest = try await GitHubAPI(transport: transport).pullRequest(at: page, token: "secret").pullRequest
        let mergeDate = merged ? Date(timeIntervalSince1970: 1_750_000_000) : nil
        #expect(pullRequest == PullRequest(number: 7, state: expected, headCommit: "abc", mergeDate: mergeDate))
    }

    /// The account still has requests left, but sent too many of them in a short time.
    @Test func aShortRefusalSaysHowLongToWait() throws {
        let url = try #require(URL(string: "https://api.github.com/user"))
        let headers = ["X-RateLimit-Remaining": "12", "X-RateLimit-Reset": "1800000000", "Retry-After": "30"]
        let response = try #require(HTTPURLResponse(url: url, statusCode: 403, httpVersion: nil, headerFields: headers))
        #expect(response.isRateLimited)
        #expect(response.rateLimitEnd(from: .distantPast) == Date.distantPast.addingTimeInterval(30))
    }

    @Test func anAnswerIsNeverReused() {
        #expect(URLSessionTransport.configuration.urlCache == nil)
    }

    @Test func anotherPageIsNotAPullRequest() async throws {
        let page = try #require(URL(string: "https://github.com/acme/payments/issues/7"))
        await #expect(throws: GitHubError.unexpected) {
            try await GitHubAPI(transport: StubTransport([:])).pullRequest(at: page, token: "secret")
        }
    }

    private func repository(_ owner: String, _ name: String, archived: Bool = false) -> String {
        #"{"name":"\#(name)","owner":{"login":"\#(owner)"},"private":\#(name == "payments"),"archived":\#(archived),"disabled":false,"pushed_at":\#(name == "payments" ? "\"2025-06-15T15:06:40Z\"" : "null")}"#
    }
}
