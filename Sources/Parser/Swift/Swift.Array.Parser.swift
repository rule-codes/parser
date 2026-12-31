extension Swift.Array where Element: Equatable {

    @frozen public struct Parser<Input: Swift::Collection>: Parser::Parsing
    where Input.SubSequence == Input, Input.Element == Element {

        public let wrapped: [Element]

        @inlinable
        public init(_ wrapped: [Element]) {
            self.wrapped = wrapped
        }
    }
}

extension Swift.Array.Parser where Element: Equatable & Copyable {

    public typealias Output = Void

    public typealias Failure = Self.Error

    public typealias Error = Swift::Slice<[Element]>.Parser<Input>.Error

    @inlinable
    public borrowing func parse(_ input: inout Input) throws(Self.Error) {
        try wrapped.parser(for: Input.self).parse(&input)
    }
}

extension Parser::Parser.Builder
where Input: Swift::Collection, Input.SubSequence == Input, Input.Element: Equatable {
    @inlinable
    public static func buildExpression(
        _ literal: [Input.Element]
    ) -> [Input.Element].Parser<Input> {
        .init(literal)
    }
}

extension Swift.Array.Parser: Swift.Equatable where Input: Swift.Equatable {}
