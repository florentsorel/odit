enum FixSchema {
    static let text = """
    {
      "type": "object",
      "additionalProperties": false,
      "required": ["summary"],
      "properties": { "summary": { "type": "string" } }
    }
    """
}
