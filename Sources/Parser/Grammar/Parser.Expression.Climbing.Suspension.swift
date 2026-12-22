extension Parser.Expression.Climbing {

    @usableFromInline
    struct Suspension {
        @usableFromInline let lhs: Operand
        @usableFromInline let op: Parser.Expression.Operator<Operand, Op>
        @usableFromInline let before: Input.Checkpoint
        @usableFromInline let floor: Bound
        @usableFromInline let entry: Input.Checkpoint

        @inlinable
        init(
            lhs: Operand,
            op: Parser.Expression.Operator<Operand, Op>,
            before: Input.Checkpoint,
            floor: Bound,
            entry: Input.Checkpoint
        ) {
            self.lhs = lhs
            self.op = op
            self.before = before
            self.floor = floor
            self.entry = entry
        }
    }
}
