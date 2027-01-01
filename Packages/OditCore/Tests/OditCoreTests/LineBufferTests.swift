import Foundation
@testable import OditCore
import Testing

struct LineBufferTests {
    @Test func aLineIsGivenOnceItIsComplete() {
        var buffer = LineBuffer()
        #expect(buffer.add(Data("one\ntw".utf8)) == ["one"])
        #expect(buffer.add(Data()).isEmpty)
        #expect(buffer.add(Data("o\n\nthree\n".utf8)) == ["two", "three"])
    }

    @Test func aCharacterCutInTwoIsKept() {
        var buffer = LineBuffer()
        let bytes = Data("é\n".utf8)
        #expect(buffer.add(bytes.prefix(1)).isEmpty)
        #expect(buffer.add(bytes.dropFirst()) == ["é"])
    }
}
