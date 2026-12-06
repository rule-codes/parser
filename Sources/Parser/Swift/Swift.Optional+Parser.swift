extension Swift::Optional
where
    Wrapped: Parser::Parsing,
    Wrapped.Input: ~Copyable & ~Escapable,
    Wrapped.Output: ~Copyable & Escapable
{

    public struct Parser: Parser::Parsing {

        public let wrapped: Wrapped?

        @inlinable
        public init(_ wrapped: Wrapped?) {
            self.wrapped = wrapped
        }
    }
}

extension Swift::Optional.Parser where Wrapped: Parser::Parsing, Wrapped.Input: ~Copyable & ~Escapable, Wrapped.Output: ~Copyable & Escapable {
    public typealias Input = Wrapped.Input

    public typealias Output = Wrapped.Output?

    public typealias Failure = Wrapped.Failure
}

extension Swift::Optional.Parser where Wrapped: Parser::Parsing, Wrapped.Input: ~Copyable & ~Escapable, Wrapped.Output: ~Copyable & Escapable {
    @inlinable
    public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
        guard let wrapped else {
            return nil
        }
        return try wrapped.parse(&input)
    }
}

extension Parser::Parser.Builder where Input: ~Copyable & ~Escapable {

    @inlinable
    public static func buildOptional<P: Parser::Parsing>(
        _ parser: P?
    ) -> Swift::Optional<P>.Parser
    where
        P.Input == Input,
        P.Input: ~Copyable & ~Escapable,
        P.Output: ~Copyable & Escapable
    {
        .init(parser)
    }

    @available(*, deprecated, renamed: "buildOptional(_:)")
    @inlinable
    public static func buildIf<P: Parser::Parsing>(
        _ parser: P?
    ) -> Swift::Optional<P>.Parser
    where
        P.Input == Input,
        P.Input: ~Copyable & ~Escapable,
        P.Output: ~Copyable & Escapable
    {
        buildOptional(parser)
    }
}
