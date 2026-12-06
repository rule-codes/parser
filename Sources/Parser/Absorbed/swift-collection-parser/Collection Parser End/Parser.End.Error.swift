#if CollectionLeaves
    public import Collection

    extension Parser::Parser.End where Input: Collection.Slice.`Protocol` {
        public enum Error: Swift::Error, Equatable {
            case expectedEnd(remaining: Int)
        }
    }
#endif
