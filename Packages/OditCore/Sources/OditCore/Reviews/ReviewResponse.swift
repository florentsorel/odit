import Foundation

struct ReviewResponse: Decodable {
    struct Content: Decodable {
        let repository: Repository
    }

    struct Repository: Decodable {
        let pullRequest: PullRequest
    }

    struct PullRequest: Decodable {
        let reviews: Nodes<Review>
        let reviewThreads: Nodes<Thread>
    }

    struct Nodes<Node: Decodable>: Decodable {
        let nodes: [Node]
    }

    struct Review: Decodable {
        let id: String
        let author: Author?
        let body: String
        let url: URL?
    }

    struct Thread: Decodable {
        let id: String
        let isResolved: Bool
        let isOutdated: Bool
        let path: String
        let startLine: Int?
        let line: Int?
        let originalStartLine: Int?
        let originalLine: Int?
        let comments: Nodes<Comment>
    }

    struct Comment: Decodable {
        let author: Author?
        let body: String
        let url: URL?
        let diffHunk: String
    }

    struct Author: Decodable {
        let login: String
        let __typename: String
    }

    let data: Content

    var threads: [ReviewThread] {
        let pullRequest = data.repository.pullRequest
        return pullRequest.reviews.nodes.compactMap(\.thread)
            + pullRequest.reviewThreads.nodes.filter { !$0.isResolved }.map(\.thread)
    }
}

extension ReviewResponse.Review {
    /// A bot sums up in the review what its remarks already say.
    fileprivate var thread: ReviewThread? {
        let comment = ReviewThread.Comment(author: author, body: body, page: url)
        return comment.isBot || comment.body.isEmpty ? nil : ReviewThread(id: id, comments: [comment])
    }
}

extension ReviewResponse.Thread {
    /// A remark that is outdated only has the lines it was made on.
    private var lines: ClosedRange<Int>? {
        let (start, end) = line == nil ? (originalStartLine, originalLine) : (startLine, line)
        return end.map { min(start ?? $0, $0)...$0 }
    }

    fileprivate var thread: ReviewThread {
        ReviewThread(
            id: id,
            path: path,
            lines: lines,
            isOutdated: isOutdated,
            comments: comments.nodes.map { ReviewThread.Comment(author: $0.author, body: $0.body, page: $0.url) },
            diffHunk: comments.nodes.first?.diffHunk ?? ""
        )
    }
}

extension ReviewThread.Comment {
    /// GitHub gives no author for a deleted account, and shows it as `ghost`.
    fileprivate init(author: ReviewResponse.Author?, body: String, page: URL?) {
        self.init(
            author: author?.login ?? "ghost",
            isBot: author?.__typename == "Bot",
            body: body.trimmingCharacters(in: .whitespacesAndNewlines),
            page: page
        )
    }
}
