#if IteratorLeaves
    extension Parser.First {

        public enum Error: Swift::Error, Equatable {

            case unexpected(expected: String)
        }
    }
#endif
