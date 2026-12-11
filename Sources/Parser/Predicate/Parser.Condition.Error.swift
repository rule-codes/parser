#if Predicate
    extension Parser.Condition {

        @frozen public enum Error: Swift::Error, Equatable {
            case empty
            case rejected
        }
    }
#endif
