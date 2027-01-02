/// The findings are saved first, and the choices only once they are: the queue and the date of the last audit would
/// otherwise say that a repository was audited when its findings are lost. What was not saved is tried again the next
/// time.
public struct WorkspaceSaver {
    private let historyStore: (any AuditHistoryStore)?
    private let saveChoices: (RepositoryChoices) -> Void
    private var savedHistory: AuditHistory
    private var savedChoices: RepositoryChoices

    public init(
        saved workspace: Workspace,
        historyStore: (any AuditHistoryStore)?,
        saveChoices: @escaping (RepositoryChoices) -> Void
    ) {
        self.historyStore = historyStore
        self.saveChoices = saveChoices
        savedHistory = workspace.history
        savedChoices = workspace.choices
    }

    public mutating func save(_ workspace: Workspace) throws {
        if workspace.history != savedHistory {
            try historyStore?.save(workspace.history)
            savedHistory = workspace.history
        }
        if workspace.choices != savedChoices {
            saveChoices(workspace.choices)
            savedChoices = workspace.choices
        }
    }
}
