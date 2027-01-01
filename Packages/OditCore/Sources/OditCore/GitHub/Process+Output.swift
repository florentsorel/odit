import Foundation

extension Process {
    static func output(of executable: URL, arguments: [String]) async throws -> String? {
        let process = Process()
        let output = Pipe()
        process.executableURL = executable
        process.arguments = arguments
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = output
        process.standardError = FileHandle.nullDevice
        let status = try await process.exitStatus()
        let data = try output.fileHandleForReading.readToEnd() ?? Data()
        return status == 0 ? String(data: data, encoding: .utf8) : nil
    }

    private func exitStatus() async throws -> Int32 {
        try await withCheckedThrowingContinuation { continuation in
            terminationHandler = { continuation.resume(returning: $0.terminationStatus) }
            do {
                try run()
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
