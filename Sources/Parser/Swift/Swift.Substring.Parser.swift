extension Swift::Substring {

    @frozen public struct Parser: Parser::Parsing {

        public let wrapped: Swift::Substring

        @inlinable
        public init(_ wrapped: Swift::Substring) {
            self.wrapped = wrapped
        }
    }
}

extension Swift::Substring.Parser {
    public typealias Input = Substring

    public typealias Output = Void

    public typealias Failure = Self.Error

    public typealias Error = Swift::Slice<Swift::Substring>.Parser<Input>.Error
}

extension Swift::Substring.Parser {
    @inlinable
    public borrowing func parse(_ input: inout Substring) throws(Self.Error) {
        guard let end = Parser::Parser.prefix(of: input, matching: wrapped) else { throw .mismatch }
        input = input[end...]
    }
}

extension Parser::Parser.Builder where Input == Substring {
    @inlinable
    public static func buildExpression(_ literal: Swift::Substring) -> Swift::Substring.Parser {
        .init(literal)
    }
}

extension Swift::Substring.Parser: Swift.Equatable {}
extension Swift::Substring.Parser: Swift.Hashable {}
