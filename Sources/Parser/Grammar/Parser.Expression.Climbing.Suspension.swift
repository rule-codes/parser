extension Parser.Expression.Climbing {

    @usableFromInline
    struct Suspension {
        @usableFromInline let lhs: Operand
        @usableFromInline let pending: Pending
        @usableFromInline let before: Input.Checkpoint
        @usableFromInline let floor: Bound
        @usableFromInline let entry: Input.Checkpoint

        @inlinable
        init(
            lhs: Operand,
            pending: Pending,
            before: Input.Checkpoint,
            floor: Bound,
            entry: Input.Checkpoint
        ) {
            self.lhs = lhs
            self.pending = pending
            self.before = before
            self.floor = floor
            self.entry = entry
        }
    }
}
