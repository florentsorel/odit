import Foundation

struct LineBuffer {
    private static let newline = UInt8(ascii: "\n")
    private var pending = Data()

    mutating func add(_ data: Data) -> [String] {
        pending.append(data)
        guard let end = pending.lastIndex(of: Self.newline) else { return [] }
        let lines = pending[..<end].split(separator: Self.newline).map { String(decoding: $0, as: UTF8.self) }
        pending = Data(pending[pending.index(after: end)...])
        return lines
    }
}
