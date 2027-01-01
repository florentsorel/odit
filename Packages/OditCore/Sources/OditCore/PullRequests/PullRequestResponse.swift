import Foundation

struct PullRequestResponse: Decodable {
    struct Head: Decodable {
        let sha: String
    }

    let number: Int
    let state: String
    let merged: Bool
    let mergedAt: Date?
    let head: Head

    var pullRequest: PullRequest {
        PullRequest(
            number: number,
            state: merged ? .merged : state == "closed" ? .closed : .open,
            headCommit: head.sha,
            mergeDate: mergedAt
        )
    }
}
