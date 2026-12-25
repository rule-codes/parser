public import Cardinal
public import Checkpoint

extension Parser.Expression {
    // UNFROZEN: the expression grammar is still being designed and this record will gain fields.
    public struct Climbing<Atom: Parsing, Op: Parsing>
    where
        Atom.Input == Op.Input,
        Atom.Input: Copyable & Checkpoint.`Protocol`,
        Atom.Input.Checkpoint: Comparable
    {

        @usableFromInline
        let atom: Atom

        @usableFromInline
        let operators: [Operator<Operand, Op>]

        @usableFromInline
        let prefixOps: [Prefix<Operand, Op>]

        @usableFromInline
        let postfixOps: [Postfix<Operand, Op>]

        @usableFromInline
        let ternaryOps: [Ternary<Operand, Op>]

        @inlinable
        public init(
            atom: Atom,
            operators: [Operator<Operand, Op>],
            prefix: [Prefix<Operand, Op>] = [],
            postfix: [Postfix<Operand, Op>] = [],
            ternary: [Ternary<Operand, Op>] = []
        ) {
            self.atom = atom

            self.operators = operators.sorted { $0.precedence > $1.precedence }
            self.prefixOps = prefix
            self.postfixOps = postfix
            self.ternaryOps = ternary
        }
    }
}
