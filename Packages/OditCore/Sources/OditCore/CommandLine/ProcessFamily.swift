import Darwin

/// A command and the processes it started. macOS gives each command a group of its own, which its processes share even
/// once their parent ended. One that left the group is found through its parent, and remembered from then on.
struct ProcessFamily: Sendable {
    let root: pid_t
    private(set) var members: Set<pid_t>

    init(root: pid_t) {
        self.root = root
        members = [root]
    }

    /// Without a list, nothing says that a process ended, so none is forgotten.
    mutating func update(from processes: [SystemProcess]?) {
        guard let processes else { return }
        let children = Dictionary(grouping: processes, by: \.parentID)
        var found: Set<pid_t> = []
        var pending = processes.filter { $0.id == root || $0.groupID == root || members.contains($0.id) }
        while let process = pending.popLast() {
            if found.insert(process.id).inserted {
                pending += children[process.id] ?? []
            }
        }
        members = found
    }

    func send(_ signal: Int32) {
        for member in members {
            kill(member, signal)
        }
    }
}
