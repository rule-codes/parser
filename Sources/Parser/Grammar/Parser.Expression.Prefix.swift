extension Parser.Expression {
    // UNFROZEN: the expression grammar is still being designed and this record will gain fields.
    public struct Prefix<Operand, Op: Parsing> {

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
            apply: @escaping (Op.Output, Operand) -> Operand
        ) {
            self.parser = parser
            self.function = .output(apply)
        }
    }
}

extension Parser.Expression.Prefix {

    @inlinable
    public func apply(_ output: Op.Output, _ operand: Operand) -> Operand {
        switch function {
        case .operand(let apply): apply(operand)

        case .output(let apply): apply(output, operand)
        }
    }
}
