public import Cardinal

extension Parser.Expression {
    // UNFROZEN: the expression grammar is still being designed and this record will gain fields.
    public struct Ternary<Operand, Op: Parsing> {

        public let opening: Op

        public let closing: Op

        public let precedence: Cardinal

        public let associativity: Associativity

        @usableFromInline let function: Function

        @inlinable
        public init(
            opening: Op,
            closing: Op,
            precedence: Cardinal,
            associativity: Associativity,
            apply: @escaping (Operand, Operand, Operand) -> Operand
        ) {
            self.opening = opening
            self.closing = closing
            self.precedence = precedence
            self.associativity = associativity
            self.function = .operands(apply)
        }

        @inlinable
        public init(
            opening: Op,
            closing: Op,
            precedence: Cardinal,
            associativity: Associativity,
            apply: @escaping (Operand, Op.Output, Operand, Op.Output, Operand) -> Operand
        ) {
            self.opening = opening
            self.closing = closing
            self.precedence = precedence
            self.associativity = associativity
            self.function = .outputs(apply)
        }
    }
}

extension Parser.Expression.Ternary {

    @inlinable
    public func apply(
        _ first: Operand,
        _ opening: Op.Output,
        _ second: Operand,
        _ closing: Op.Output,
        _ third: Operand
    ) -> Operand {
        switch function {
        case .operands(let apply): apply(first, second, third)

        case .outputs(let apply): apply(first, opening, second, closing, third)
        }
    }
}
