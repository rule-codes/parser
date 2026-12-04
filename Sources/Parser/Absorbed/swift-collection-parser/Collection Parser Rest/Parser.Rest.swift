#if CollectionLeaves
    public import Collection

    extension Parser {
        public struct Rest<Input: Collection.Slice.`Protocol`>: Parsing {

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

    @available(*, deprecated, renamed: "Parser.Rest")
    public typealias Rest = Parser.Rest
#endif
