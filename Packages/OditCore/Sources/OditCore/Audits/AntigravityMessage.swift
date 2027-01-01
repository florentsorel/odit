struct AntigravityMessage<Report: Decodable>: Decodable {
    struct Start: Decodable {
        let model: String?
    }

    struct Result: Decodable {
        let status: String
        let error: String?
        let structuredOutput: Report?
    }

    let `init`: Start?
    let stepUpdate: AntigravityStep?
    let result: Result?
}
