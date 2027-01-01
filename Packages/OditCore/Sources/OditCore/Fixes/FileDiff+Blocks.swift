extension FileDiff {
    public enum BlockPosition: Sendable {
        case first
        case middle
        case last
        case only
    }
}

extension FileDiff.Hunk {
    /// Removed and added lines that touch are one change, so they share a block. A context line has no block.
    public func blockPosition(ofLineAt index: Int) -> FileDiff.BlockPosition? {
        guard isChanged(at: index) else { return nil }
        return switch (isChanged(at: index - 1), isChanged(at: index + 1)) {
        case (false, false): .only
        case (false, true): .first
        case (true, true): .middle
        case (true, false): .last
        }
    }

    private func isChanged(at index: Int) -> Bool {
        lines.indices.contains(index) && lines[index].kind != .context
    }
}
