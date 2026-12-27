#if Search
    public import Search

    extension Search.Selection where Pattern: Swift::Collection, Pattern.Element: Equatable {
        @frozen public struct Parser<Input: Swift::Collection>: Parser::Parsing
        where Input.SubSequence == Input, Input.Element == Pattern.Element {
            public let wrapped: Search<Pattern>.Selection

            public init(_ wrapped: Search<Pattern>.Selection) { self.wrapped = wrapped }
        }

        public func parser<Input: Swift::Collection>(for input: Input.Type) -> Parser<Input>
        where Input.SubSequence == Input, Input.Element == Pattern.Element {
            .init(self)
        }
    }

    extension Search.Selection.Parser {
        public typealias Output = Input

        public typealias Failure = Search<Pattern>.Error

        @inlinable
        public borrowing func parse(_ input: inout Input) throws(Failure) -> Input {
            let end = try wrapped.end(
                from: input.startIndex,
                advance: { position in
                    position == input.endIndex ? nil : input.index(after: position)
                },
                matching: { delimiter, position in
                    input.end(of: delimiter, from: position)
                }
            )
            let output = input[..<end]
            input = input[end...]
            return output
        }
    }

    extension Parser::Parser.Builder where Input: Swift::Collection, Input.SubSequence == Input {
        public static func buildExpression<D: Swift::Collection>(_ selection: Search<D>.Selection) -> Search<D>.Selection.Parser<Input>
        where D.Element: Equatable, D.Element == Input.Element {
            .init(selection)
        }
    }

#endif
