import Foundation

public struct MacCommandRunner: CommandRunner {
    private let searchPath: String

    public init(finder: ExecutableFinder = .mac) {
        searchPath = finder.searchPath
    }

    public func output(of path: String, arguments: [String]) async throws -> String? {
        try await Task.detached { [searchPath] in
            let process = Process()
            let output = Pipe()
            process.executableURL = URL(filePath: path)
            process.arguments = arguments
            process.environment = ProcessInfo.processInfo.environment.merging(["PATH": searchPath]) { $1 }
            process.standardInput = FileHandle.nullDevice
            process.standardOutput = output
            process.standardError = FileHandle.nullDevice
            try process.run()
            let data = try output.fileHandleForReading.readToEnd() ?? Data()
            process.waitUntilExit()
            return process.terminationStatus == 0 ? String(data: data, encoding: .utf8) : nil
        }.value
    }
}
