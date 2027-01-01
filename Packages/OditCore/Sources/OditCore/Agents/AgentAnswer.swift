public struct AgentAnswer<Report: Sendable>: Sendable {
    public var report: Report
    public let model: String?
}

extension AgentAnswer: Equatable where Report: Equatable {}
