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

    static func failure(_ message: String, rateLimit: String? = nil) -> CommandResult {
        let event = rateLimit.map { #"{"type":"rate_limit_event","rate_limit_info":\#($0)}"# + "\n" } ?? ""
        return CommandResult(status: 1, output: event + #"{"type":"result","is_error":true,"result":"\#(message)"}"#)
    }
}
