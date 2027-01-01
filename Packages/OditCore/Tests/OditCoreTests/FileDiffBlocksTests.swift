@testable import OditCore
import Testing

struct FileDiffBlocksTests {
    @Test(arguments: [
        ([.added], [.only]),
        ([.added, .added], [.first, .last]),
        ([.removed, .removed, .removed], [.first, .middle, .last]),
        ([.context, .added, .context], [nil, .only, nil]),
        ([.added, .context, .added, .added], [.only, nil, .first, .last]),
    ] as [([FileDiff.Line.Kind], [FileDiff.BlockPosition?])])
    func contextAndTheEndsOfTheHunkCloseABlock(
        kinds: [FileDiff.Line.Kind], expected: [FileDiff.BlockPosition?]
    ) {
        #expect(positions(in: kinds) == expected)
    }

    @Test func removedAndAddedLinesThatTouchShareABlock() {
        #expect(positions(in: [.removed, .added]) == [.first, .last])
        #expect(positions(in: [.removed, .removed, .added, .added]) == [.first, .middle, .middle, .last])
        #expect(positions(in: [.added, .removed, .added]) == [.first, .middle, .last])
    }

    @Test func aLineOutsideTheHunkHasNoPosition() {
        let hunk = hunk(of: [.added])
        #expect(hunk.blockPosition(ofLineAt: -1) == nil)
        #expect(hunk.blockPosition(ofLineAt: 1) == nil)
    }

    private func positions(in kinds: [FileDiff.Line.Kind]) -> [FileDiff.BlockPosition?] {
        let hunk = hunk(of: kinds)
        return hunk.lines.indices.map(hunk.blockPosition)
    }

    private func hunk(of kinds: [FileDiff.Line.Kind]) -> FileDiff.Hunk {
        FileDiff.Hunk(context: "", lines: kinds.map {
            FileDiff.Line(kind: $0, text: "", oldNumber: nil, newNumber: nil)
        })
    }
}
