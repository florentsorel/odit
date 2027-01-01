public struct CommandResult: Equatable, Sendable {
    public let status: Int32
    public let output: String
    public let errors: String

    public init(status: Int32 = 0, output: String = "", errors: String = "") {
        self.status = status
        self.output = output
        self.errors = errors
    }

    public var hasSucceeded: Bool {
        status == 0
    }
}
