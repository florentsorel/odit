import Foundation
@testable import OditCore
import Testing

struct RelativePathTests {
    private let folder = URL(filePath: "/var/folders/odit/repository")

    @Test(arguments: [
        ("/var/folders/odit/repository/src/main.go", "src/main.go"),
        ("/private/var/folders/odit/repository/missing.md", "missing.md"),
        ("src/../main.go", "main.go"),
        ("/var/folders/odit/repository-2/main.go", nil),
        ("../other/main.go", nil),
        ("/etc/hosts", nil),
    ])
    func aPathIsShownFromTheRootOfTheClone(path: String, expected: String?) {
        #expect(folder.relativePath(of: path) == expected)
    }
}
