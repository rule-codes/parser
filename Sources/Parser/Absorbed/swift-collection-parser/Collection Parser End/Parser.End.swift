#if CollectionLeaves
    public import Collection

    extension Parser {
        public struct End<Input: Collection.Slice.`Protocol`>: Parsing {
            @inlinable
            public init() {}
        }
    }

    extension Parser.End {
        public typealias Failure = Parser::Parser.End<Input>.Error
    }

    extension Parser.End {
        public typealias Output = Void
    }

    extension Parser.End {
        @inlinable
        public borrowing func parse(_ input: inout Input) throws(Failure) {
            guard input.isEmpty else {
                throw .expectedEnd(remaining: input.parserRemainingCount)
            }
        }
    }

    extension Parser::Parser.End where Input: Collection.Slice.`Protocol` {
        public enum Error: Swift::Error, Equatable {
            case expectedEnd(remaining: Int)
        }
    }

    @available(*, deprecated, renamed: "Parser.End")
    public typealias End = Parser.End
#endif
