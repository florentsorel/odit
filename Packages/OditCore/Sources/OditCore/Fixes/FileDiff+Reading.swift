extension FileDiff {
    /// Reads the output of `git diff`.
    static func read(_ text: String) -> [FileDiff] {
        var reader = DiffReader()
        for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
            reader.add(line)
        }
        return reader.files
    }
}

private struct DiffReader {
    private static let fileStart = "diff --git "

    private(set) var files: [FileDiff] = []
    private var oldNumber = 0
    private var newNumber = 0
    private var oldLinesLeft = 0
    private var newLinesLeft = 0

    /// The counts of a hunk tell where it ends: a removed line can look like the header of a file.
    mutating func add(_ line: Substring) {
        if oldLinesLeft > 0 || newLinesLeft > 0 {
            addCode(line)
        } else if line.hasPrefix(Self.fileStart) {
            files.append(FileDiff(path: Self.path(inStart: line.dropFirst(Self.fileStart.count))))
        } else if var file = files.popLast() {
            addHeader(line, to: &file)
            files.append(file)
        }
    }

    private mutating func addHeader(_ line: Substring, to file: inout FileDiff) {
        if line.hasPrefix("new file mode") {
            file.change = .added
        } else if line.hasPrefix("deleted file mode") {
            file.change = .deleted
        } else if let origin = Self.value(of: "rename from ", in: line) {
            file.change = .renamed(from: origin)
        } else if let path = Self.value(of: "rename to ", in: line) {
            file.path = path
        } else if line.hasPrefix("Binary files ") {
            file.isBinary = true
        } else if line.hasPrefix("@@ ") {
            startHunk(line, in: &file)
        }
    }

    private mutating func startHunk(_ line: Substring, in file: inout FileDiff) {
        guard let header = line.wholeMatch(of: /@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@ ?(.*)/) else { return }
        oldNumber = Int(header.1) ?? 0
        oldLinesLeft = header.2.flatMap { Int($0) } ?? 1
        newNumber = Int(header.3) ?? 0
        newLinesLeft = header.4.flatMap { Int($0) } ?? 1
        file.hunks.append(FileDiff.Hunk(context: String(header.5)))
    }

    private mutating func addCode(_ line: Substring) {
        let text = String(line.dropFirst())
        switch line.first {
        case "+":
            append(FileDiff.Line(kind: .added, text: text, oldNumber: nil, newNumber: newNumber))
            takeNew()
        case "-":
            append(FileDiff.Line(kind: .removed, text: text, oldNumber: oldNumber, newNumber: nil))
            takeOld()
        case "\\":
            return
        default:
            append(FileDiff.Line(kind: .context, text: text, oldNumber: oldNumber, newNumber: newNumber))
            takeOld()
            takeNew()
        }
    }

    private mutating func append(_ line: FileDiff.Line) {
        let file = files.count - 1
        files[file].hunks[files[file].hunks.count - 1].lines.append(line)
    }

    private mutating func takeOld() {
        oldNumber += 1
        oldLinesLeft -= 1
    }

    private mutating func takeNew() {
        newNumber += 1
        newLinesLeft -= 1
    }

    private static func value(of name: String, in line: Substring) -> String? {
        line.hasPrefix(name) ? GitPath.read(line.dropFirst(name.count)) : nil
    }

    /// The start is `a/path b/path` with the same path twice, except for a rename, which gives both paths later.
    private static func path(inStart start: Substring) -> String {
        String(GitPath.read(start.suffix((start.count - 1) / 2)).dropFirst(2))
    }
}
