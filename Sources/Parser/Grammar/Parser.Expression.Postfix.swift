extension Parser.Expression {
    // UNFROZEN: the expression grammar is still being designed and this record will gain fields.
    public struct Postfix<Operand, Op: Parsing> {

        public let parser: Op

        @usableFromInline let function: Function

        @inlinable
        public init(
            parser: Op,
            apply: @escaping (Operand) -> Operand
        ) {
            self.parser = parser
            self.function = .operand(apply)
        }

        @inlinable
        public init(
            parser: Op,
            apply: @escaping (Operand, Op.Output) -> Operand
        ) {
            self.parser = parser
            self.function = .output(apply)
        }
    }
}

extension Parser.Expression.Postfix {

    @inlinable
    public func apply(_ operand: Operand, _ output: Op.Output) -> Operand {
        switch function {
        case .operand(let apply): apply(operand)

        case .output(let apply): apply(operand, output)
        }
    }
}
