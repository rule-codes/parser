extension Parser::Parser.Builder
where Input: Swift::Collection, Input.SubSequence == Input, Input.Element: Equatable {
    @inlinable
    public static func buildExpression<Literal: Swift::BidirectionalCollection>(
        _ literal: Literal
    ) -> Swift::Slice<Literal>.Parser<Input>
    where Literal.Element == Input.Element {
        literal.parser(for: Input.self)
    }
}
