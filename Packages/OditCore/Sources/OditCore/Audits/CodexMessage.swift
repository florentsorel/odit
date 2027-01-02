import Foundation

struct CodexMessage: Decodable {
    struct Item: Decodable {
        struct Change: Decodable {
            let path: String
        }

        let type: String
        let text: String?
        let command: String?
        let changes: [Change]?
    }

    struct Failure: Decodable {
        let message: String
    }

    private struct ServerAnswer: Decodable {
        let error: Failure
    }

    let type: String
    let item: Item?
    let error: Failure?

    /// The report comes as the text of the last answer, so an answer that starts like JSON is the report.
    var auditEvents: [AuditEvent] {
        switch (type, item?.type) {
        case ("item.completed", "agent_message"):
            item?.text.map { [$0.hasPrefix("{") ? .startedReport : .said($0)] } ?? []
        case ("item.started", "command_execution"):
            item?.command.map { [.ran(command: Self.withoutShell($0))] } ?? []
        case ("item.started", "file_change"):
            (item?.changes ?? []).map { .edited(path: $0.path) }
        default:
            []
        }
    }

    /// Codex gives some errors as the server sent them, in JSON.
    var failure: String? {
        guard type == "turn.failed", let message = error?.message else { return nil }
        let answer = try? JSONDecoder().decode(ServerAnswer.self, from: Data(message.utf8))
        return answer?.error.message ?? message
    }

    /// `/bin/zsh -c 'rg -n timeout'` says no more than `rg -n timeout`.
    private static func withoutShell(_ command: String) -> String {
        guard let match = command.wholeMatch(of: /\/\S*sh -l?c (.*)/.dotMatchesNewlines()) else { return command }
        return unquoted(match.1)
    }

    /// One word of a shell command can mix both kinds of quotes: `"a"'$b'`.
    private static func unquoted(_ word: Substring) -> String {
        var text = ""
        var quote: Character?
        var isEscaped = false
        for character in word {
            if isEscaped {
                text.append(character)
                isEscaped = false
            } else if character == "\\", quote != "'" {
                isEscaped = true
            } else if character == quote {
                quote = nil
            } else if quote == nil, character == "'" || character == "\"" {
                quote = character
            } else {
                text.append(character)
            }
        }
        return text
    }
}
