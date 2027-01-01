import Foundation

/// Only the GraphQL API of GitHub says whether a remark is resolved.
struct ReviewQuery: Encodable {
    struct Variables: Encodable {
        let owner: String
        let name: String
        let number: Int
    }

    let query = """
    query($owner: String!, $name: String!, $number: Int!) {
      repository(owner: $owner, name: $name) {
        pullRequest(number: $number) {
          reviews(last: 50, states: [CHANGES_REQUESTED, COMMENTED]) {
            nodes { id author { login __typename } body url }
          }
          reviewThreads(first: 100) {
            nodes {
              id isResolved isOutdated path startLine line originalStartLine originalLine
              comments(first: 30) { nodes { author { login __typename } body url diffHunk } }
            }
          }
        }
      }
    }
    """
    let variables: Variables
}
