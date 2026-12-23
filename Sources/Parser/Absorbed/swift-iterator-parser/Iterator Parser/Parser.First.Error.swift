#if IteratorLeaves
    extension Parser.First {

        @frozen public enum Error: Swift::Error, Equatable {

            case unexpected(expected: String)
        }
    }

    extension Parser.First.Error: Swift.Hashable {}
#endif
