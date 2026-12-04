extension Parser.Expression {
    public struct Postfix<Operand, Op: Parsing> {

        public let parser: Op

        public let apply: (Operand) -> Operand

        @inlinable
        public init(
            parser: Op,
            apply: @escaping (Operand) -> Operand
        ) {
            self.parser = parser
            self.apply = apply
        }
    }
}

extension Parser.Expression {
    @available(*, deprecated, renamed: "Parser.Expression.Postfix")
    public typealias PostfixOperator = Postfix
}
