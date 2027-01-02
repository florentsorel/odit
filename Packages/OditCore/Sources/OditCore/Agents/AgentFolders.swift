import Foundation

struct AgentFolders: Sendable {
    let home: URL
    let code: URL
    let temporary: URL

    var schemaFile: URL {
        temporary.appending(path: "schema.json")
    }
}
