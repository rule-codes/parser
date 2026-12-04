#if IteratorLeaves
    extension Parser.First {

        public enum Error: Swift::Error, Equatable {

            case unexpected(expected: String)
        }
    }

    @available(*, deprecated, renamed: "Parser.First")
    public typealias EndOfInput = Parser.First
#endif
