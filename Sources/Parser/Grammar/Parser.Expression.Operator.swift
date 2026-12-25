public import Cardinal

extension Parser.Expression {
    // UNFROZEN: the expression grammar is still being designed and this record will gain fields.
    public struct Operator<Operand, Op: Parsing> {

        public let parser: Op

        public let precedence: Cardinal

        public let associativity: Associativity

        @usableFromInline let function: Function

        @inlinable
        public init(
            parser: Op,
            precedence: Cardinal,
            associativity: Associativity,
            apply: @escaping (Operand, Operand) -> Operand
        ) {
            self.parser = parser
            self.precedence = precedence
            self.associativity = associativity
            self.function = .operands(apply)
        }

        @inlinable
        public init(
            parser: Op,
            precedence: Cardinal,
            associativity: Associativity,
            apply: @escaping (Operand, Op.Output, Operand) -> Operand
        ) {
            self.parser = parser
            self.precedence = precedence
            self.associativity = associativity
            self.function = .output(apply)
        }
    }
}

extension Parser.Expression.Operator {

    @inlinable
    public func apply(_ lhs: Operand, _ output: Op.Output, _ rhs: Operand) -> Operand {
        switch function {
        case .operands(let apply): apply(lhs, rhs)

        case .output(let apply): apply(lhs, output, rhs)
        }
    }
}
