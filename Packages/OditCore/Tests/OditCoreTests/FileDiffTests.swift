@testable import OditCore
import Testing

struct FileDiffTests {
    @Test func aChangeHasItsLinesAndTheirNumbers() throws {
        let file = try #require(FileDiff.read("""
        diff --git a/src/my file.go b/src/my file.go
        index 1111111..2222222 100644
        --- a/src/my file.go
        +++ b/src/my file.go
        @@ -10,3 +10,4 @@ func call() {
         before
        -old
        +new
        +more
         after
        """).first)
        #expect(file.path == "src/my file.go")
        #expect(file.change == .modified)
        #expect(file.hunks.first?.context == "func call() {")
        #expect(file.hunks.first?.lines == [
            FileDiff.Line(kind: .context, text: "before", oldNumber: 10, newNumber: 10),
            FileDiff.Line(kind: .removed, text: "old", oldNumber: 11, newNumber: nil),
            FileDiff.Line(kind: .added, text: "new", oldNumber: nil, newNumber: 11),
            FileDiff.Line(kind: .added, text: "more", oldNumber: nil, newNumber: 12),
            FileDiff.Line(kind: .context, text: "after", oldNumber: 12, newNumber: 13),
        ])
        #expect((file.addedLineCount, file.removedLineCount) == (2, 1))
    }

    @Test func everyKindOfFileIsRecognized() {
        let files = FileDiff.read("""
        diff --git a/new.txt b/new.txt
        new file mode 100644
        --- /dev/null
        +++ b/new.txt
        @@ -0,0 +1 @@
        +hello
        \\ No newline at end of file
        diff --git a/old.txt b/old.txt
        deleted file mode 100644
        --- a/old.txt
        +++ /dev/null
        @@ -1 +0,0 @@
        -bye
        diff --git a/before.txt b/after.txt
        similarity index 100%
        rename from before.txt
        rename to after.txt
        diff --git a/logo.png b/logo.png
        Binary files a/logo.png and b/logo.png differ
        """)
        #expect(files.map(\.path) == ["new.txt", "old.txt", "after.txt", "logo.png"])
        #expect(files.map(\.change) == [.added, .deleted, .renamed(from: "before.txt"), .modified])
        #expect(files.map(\.isBinary) == [false, false, false, true])
        #expect(files[0].hunks.first?.lines.map(\.text) == ["hello"])
    }

    @Test func codeThatLooksLikeAHeaderStaysCode() {
        let files = FileDiff.read("""
        diff --git a/a.sql b/a.sql
        --- a/a.sql
        +++ b/a.sql
        @@ -1,2 +1,2 @@
        --- a comment
        +++ b
        -diff --git a/x b/x
        +end
        """)
        #expect(files.count == 1)
        #expect(files[0].hunks[0].lines.map(\.text) == ["-- a comment", "++ b", "diff --git a/x b/x", "end"])
    }

    @Test func anUnusualPathIsReadable() {
        let files = FileDiff.read(#"""
        diff --git "a/a \"quoted\" na\303\257ve.txt" "b/a \"quoted\" na\303\257ve.txt"
        new file mode 100644
        diff --git "a/one\ttab.txt" b/two.txt
        rename from "one\ttab.txt"
        rename to two.txt
        """#)
        #expect(files.map(\.path) == [#"a "quoted" naïve.txt"#, "two.txt"])
        #expect(files.last?.change == .renamed(from: "one\ttab.txt"))
    }

    @Test func noChangeGivesNoFile() {
        #expect(FileDiff.read("").isEmpty)
    }
}
