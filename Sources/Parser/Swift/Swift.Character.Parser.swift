extension Swift::Character {

    @frozen public struct Parser: Parser::Parsing {

        public let wrapped: Swift::Character

        @inlinable
        public init(_ wrapped: Swift::Character) {
            self.wrapped = wrapped
        }
    }
}

extension Swift::Character.Parser {
    public typealias Input = Substring

    public typealias Output = Void

    public typealias Failure = Self.Error

    public typealias Error = Swift::Slice<Swift::CollectionOfOne<Swift::Character>>.Parser<Input>.Error
}

extension Swift::Character.Parser {
    @inlinable
    public borrowing func parse(_ input: inout Substring) throws(Self.Error) {
        guard let first = input.first, first == wrapped else { throw .mismatch }
        input = input.dropFirst()
    }
}

extension Parser::Parser.Builder where Input == Substring {
    @inlinable
    public static func buildExpression(_ literal: Swift::Character) -> Swift::Character.Parser {
        .init(literal)
    }
}

extension Swift::Character.Parser: Swift.Equatable {}
extension Swift::Character.Parser: Swift.Hashable {}
