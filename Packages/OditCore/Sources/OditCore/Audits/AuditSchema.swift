enum AuditSchema {
    /// Recurring errors are read in production logs, which an audit of the code does not see.
    static let categories = FindingCategory.allCases.filter { $0 != .errors }

    static let text = """
    {
      "type": "object",
      "additionalProperties": false,
      "required": ["summary", "findings"],
      "properties": {
        "summary": { "type": "string" },
        "findings": {
          "type": "array",
          "items": {
            "type": "object",
            "additionalProperties": false,
            "required": [
              "title", "category", "severity", "impact", "exposure", "confidence", "effort", "proof", "fix", "locations"
            ],
            "properties": {
              "title": { "type": "string" },
              "category": { "type": "string", "enum": [\(list(categories.map(\.rawValue)))] },
              "severity": { "type": "string", "enum": [\(list(Severity.allCases.map(\.rawValue)))] },
              "impact": { "type": "integer", "enum": [1, 2, 3, 4, 5] },
              "exposure": { "type": "integer", "enum": [1, 2, 3, 4, 5] },
              "confidence": { "type": "integer", "enum": [1, 2, 3, 4, 5] },
              "effort": { "type": "integer", "enum": [1, 2, 3, 4, 5] },
              "proof": { "type": "string" },
              "fix": { "type": "string" },
              "locations": {
                "type": "array",
                "items": {
                  "type": "object",
                  "additionalProperties": false,
                  "required": ["path", "line"],
                  "properties": { "path": { "type": "string" }, "line": { "type": "integer" } }
                }
              }
            }
          }
        }
      }
    }
    """

    private static func list(_ values: [String]) -> String {
        values.map { "\"\($0)\"" }.joined(separator: ", ")
    }
}
