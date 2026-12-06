#if CollectionLeaves

    extension Parser::Parser.Prefix.While {

        public enum Error: Swift::Error, Equatable {

            case countTooLow(expected: Int, got: Int)
        }
    }
#endif
