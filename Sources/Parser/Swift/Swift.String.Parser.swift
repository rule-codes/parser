extension Swift::String {

    @frozen public struct Parser: Parser::Parsing {

        public let wrapped: Swift::String

        @inlinable
        public init(_ wrapped: Swift::String) {
            self.wrapped = wrapped
        }
    }
}

extension Swift::String.Parser {
    public typealias Input = Substring

    public typealias Output = Void

    public typealias Failure = Self.Error

    public typealias Error = Swift::Slice<Swift::String>.Parser<Input>.Error
}

extension Swift::String.Parser {
    @inlinable
    public borrowing func parse(_ input: inout Substring) throws(Self.Error) {
        guard let end = Parser::Parser.prefix(of: input, matching: wrapped) else { throw .mismatch }
        input = input[end...]
    }
}

extension Parser::Parser.Builder where Input == Substring {
    @inlinable
    public static func buildExpression(_ literal: Swift::String) -> Swift::String.Parser {
        .init(literal)
    }
}

extension Parser::Parser {
    @inlinable
    package static func prefix(of input: Substring, matching text: some StringProtocol) -> Substring.Index? {
        var end = input.startIndex
        for character in text {
            guard end != input.endIndex, input[end] == character else { return nil }
            input.formIndex(after: &end)
        }
        return end
    }
}

extension Swift::String.Parser: Swift.Equatable {}
extension Swift::String.Parser: Swift.Hashable {}
