import Darwin

struct SystemProcess: Equatable, Sendable {
    private static let attempts = 5

    let id: pid_t
    let parentID: pid_t
    let groupID: pid_t

    /// Nothing when macOS does not give the list, which is not the same as an empty one. The list can grow between the
    /// question about its size and the answer, so each attempt leaves more room.
    static func all() -> [SystemProcess]? {
        for attempt in 1...attempts {
            guard let size = listSize() else { return nil }
            if let entries = entries(count: size / MemoryLayout<kinfo_proc>.stride * (attempt + 1)) { return entries }
            guard errno == ENOMEM else { return nil }
        }
        return nil
    }

    private static func listSize() -> Int? {
        var query = [CTL_KERN, KERN_PROC, KERN_PROC_ALL]
        var size = 0
        return sysctl(&query, UInt32(query.count), nil, &size, nil, 0) == 0 ? size : nil
    }

    private static func entries(count: Int) -> [SystemProcess]? {
        var query = [CTL_KERN, KERN_PROC, KERN_PROC_ALL]
        var entries = [kinfo_proc](repeating: kinfo_proc(), count: count)
        var size = count * MemoryLayout<kinfo_proc>.stride
        guard sysctl(&query, UInt32(query.count), &entries, &size, nil, 0) == 0 else { return nil }
        return entries.prefix(size / MemoryLayout<kinfo_proc>.stride).filter(\.isRunning).map {
            SystemProcess(id: $0.kp_proc.p_pid, parentID: $0.kp_eproc.e_ppid, groupID: $0.kp_eproc.e_pgid)
        }
    }
}

extension kinfo_proc {
    /// A process that ended stays in the list until its parent asks for its result.
    fileprivate var isRunning: Bool {
        Int32(kp_proc.p_stat) != SZOMB
    }
}
