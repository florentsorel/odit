struct ToolInstructions: Equatable, Sendable {
    private static let listedFiles = 1000

    let text: String
    let files: [String]

    var section: String {
        let listed = files.prefix(Self.listedFiles).joined(separator: "\n")
        let hidden = files.count - Self.listedFiles
        return """
        # Tools

        \(text)

        Files of the repository. This list helps you choose the part to audit: do not read it from top to bottom.
        \(listed)\(hidden > 0 ? "\n(and \(hidden) more)" : "")
        """
    }
}
