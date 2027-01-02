extension [Finding] {
    public var worst: Finding? {
        self.min { lhs, rhs in
            lhs.severity == rhs.severity ? Finding.triageOrder(lhs, rhs) : lhs.severity > rhs.severity
        }
    }
}
