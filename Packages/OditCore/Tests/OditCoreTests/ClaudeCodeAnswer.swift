import OditCore

enum ClaudeCodeAnswer {
    static func success(locations: [String] = []) -> CommandResult {
        let list = locations.map { #"{"path":"\#($0)","line":12}"# }.joined(separator: ",")
        return CommandResult(output: """
        {"type":"system","subtype":"init","model":"claude-opus"}
        {"type":"assistant","message":{"content":[]}}
        {"type":"result","is_error":false,"result":"{}","structured_output":{"summary":"Looked at the client.",\
        "findings":[{"title":"No timeout","category":"reliability","severity":"high","impact":4,"exposure":3,\
        "confidence":4,"effort":1,"proof":"p","fix":"f","locations":[\(list)]}]}}
        """)
    }

    static func failure(_ message: String) -> CommandResult {
        CommandResult(status: 1, output: #"{"type":"result","is_error":true,"result":"\#(message)"}"#)
    }
}
