#if IteratorLeaves
    public import Iterator

    extension Parser {
        public struct Literal<Input: Iterator.`Protocol` & ~Copyable & ~Escapable>: Parsing
        where Input.Element: Equatable & Copyable & Escapable, Input.Failure == Never {
            public enum Error: Swift::Error, Equatable { case mismatch }
            public let elements: [Input.Element]

            @inlinable public init(_ elements: [Input.Element]) { self.elements = elements }
        }
    }

    extension Parser.Literal where Input: ~Copyable & ~Escapable {
        public typealias Output = Void

        public typealias Failure = Error
    }

    extension Parser.Literal where Input: ~Copyable & ~Escapable {
        @inlinable public borrowing func parse(_ input: inout Input) throws(Error) {
            for expected in elements {
                guard let actual = input.next(), actual == expected else { throw .mismatch }
            }
        }
    }

    @available(*, deprecated, renamed: "Parser.Literal")
    public typealias ConsumingLiteral = Parser.Literal
#endif
