#if CollectionLeaves
    public import Collection

    extension Parser {
        @frozen public struct Rest<Input: Collection.Slice.`Protocol`>: Parsing {

            @inlinable
            public init() {}
        }
    }

    extension Parser.Rest {
        public typealias Output = Input

        public typealias Failure = Never
    }

    extension Parser.Rest {
        @inlinable
        public borrowing func parse(_ input: inout Input) -> Output {
            let result = input
            input = input[input.endIndex...]
            return result
        }
    }

    extension Parser.Rest: Swift.Equatable where Input: Swift.Equatable {}
    extension Parser.Rest: Swift.Hashable where Input: Swift.Hashable {}
#endif
