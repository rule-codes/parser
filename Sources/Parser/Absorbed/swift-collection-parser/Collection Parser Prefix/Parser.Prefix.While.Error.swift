#if CollectionLeaves

    extension Parser::Parser.Prefix.While {

        @frozen public enum Error: Swift::Error, Equatable {

            case countTooLow(expected: Int, got: Int)
        }
    }
#endif
