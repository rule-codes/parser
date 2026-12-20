extension Swift::Slice where Base.Element: Equatable {

    @frozen public struct Parser<Input: Swift::Collection>: Parser::Parsing
    where Input.SubSequence == Input, Input.Element == Base.Element {

        public let wrapped: Swift::Slice<Base>

        @inlinable
        public init(_ wrapped: Swift::Slice<Base>) { self.wrapped = wrapped }
    }
}

extension Swift::Slice.Parser where Base.Element: Equatable & Copyable {

    public typealias Output = Void

    public typealias Failure = Self.Error

    @inlinable
    public borrowing func parse(_ input: inout Input) throws(Self.Error) {
        var end = input.startIndex
        for element in wrapped {
            guard end != input.endIndex, input[end] == element else { throw .mismatch }
            input.formIndex(after: &end)
        }
        input = input[end...]
    }
}
