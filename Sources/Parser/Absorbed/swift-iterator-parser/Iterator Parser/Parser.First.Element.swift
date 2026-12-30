#if IteratorLeaves
    public import Iterator

    extension Parser::Parser.First {

        @frozen public struct Element<Source: Iterator.`Protocol` & ~Copyable & ~Escapable>: Parsing
        where Source.Element: Copyable & Escapable, Source.Failure == Never {

            @inlinable
            public init() {}
        }
    }

    extension Parser::Parser.First.Element where Source: ~Copyable & ~Escapable {
        public typealias Input = Source

        public typealias Output = Source.Element

        public typealias Failure = Parser::Parser.First.Error
    }

    extension Parser::Parser.First.Element where Source: ~Copyable & ~Escapable {
        @inlinable
        public borrowing func parse(_ input: inout Source) throws(Failure) -> Output {
            guard let element = input.next() else {
                throw .unexpected(expected: "any element")
            }

            return element
        }
    }

    extension Parser::Parser.First.Element: Swift.Equatable where Source: Swift.Equatable {}
    extension Parser::Parser.First.Element: Swift.Hashable where Source: Swift.Hashable {}
#endif
