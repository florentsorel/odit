public struct ReviewRequest: Equatable, Sendable {
    public let fix: FixRequest
    public let threads: [ReviewThread]

    public init(fix: FixRequest, threads: [ReviewThread]) {
        self.fix = fix
        self.threads = threads
    }
}
