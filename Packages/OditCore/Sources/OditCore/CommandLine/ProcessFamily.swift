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

    /// What a command that ended left behind. macOS gives no number that is still the one of a group, so a process that
    /// has the number of the command is a stranger and nothing is left.
    static func leftovers(of root: pid_t, in processes: [SystemProcess]) -> ProcessFamily? {
        guard !processes.contains(where: { $0.id == root }) else { return nil }
        var family = ProcessFamily(root: root)
        family.update(from: processes)
        return family.members.isEmpty ? nil : family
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
