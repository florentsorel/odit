struct PastCommit: Decodable {
    struct Content: Decodable {
        struct Author: Decodable {
            let email: String
        }

        let author: Author
    }

    let commit: Content
}
