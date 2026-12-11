public import Cardinal
extension Parser.Expression {
    @frozen public struct Operator<Operand, Op: Parsing> {

        public let parser: Op

        public let precedence: Cardinal

        public let associativity: Associativity

        public let apply: (Operand, Operand) -> Operand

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
            self.apply = apply
        }
    }
}
