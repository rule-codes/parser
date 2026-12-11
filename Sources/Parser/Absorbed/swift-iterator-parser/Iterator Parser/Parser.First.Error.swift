#if IteratorLeaves
    extension Parser.First {

        @frozen public enum Error: Swift::Error, Equatable {

            case unexpected(expected: String)
        }
    }
#endif
