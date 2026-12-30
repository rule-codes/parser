#if CollectionLeaves
    public import Collection

    extension Parser {
        @frozen public struct End<Input: Collection.Slice.`Protocol`>: Parsing {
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
                throw .expectedEnd(remaining: Int(clamping: input.count))
            }
        }
    }

    extension Parser.End: Swift.Equatable where Input: Swift.Equatable {}
    extension Parser.End: Swift.Hashable where Input: Swift.Hashable {}
#endif
