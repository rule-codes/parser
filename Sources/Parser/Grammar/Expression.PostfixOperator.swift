public import Parser_Core

extension Expression {
    public struct PostfixOperator<Operand, Op: Parsing> {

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
